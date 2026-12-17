# MetroEats Star Schema and Dashboard (ALY6600 Final Project)

Marwan-Toure Alassane · ALY6600 Data Warehousing & Querying · Instructor: Alireza Samea

## 1. Project overview
MetroEats is a food delivery business. Its raw order data had 3 duplicate order lines, five spellings of its two order statuses, and 62 order lines with a quantity of 99 that could not be confirmed. In Milestone 1, I profiled the data and normalized it into nf_ tables; in Milestone 2, I answered business questions with SQL; in Milestone 3, I built a star schema with dbt on BigQuery; and in Milestone 4, I built a Power BI dashboard on that star schema.

## 2. Data sources
Five raw tables in `lab1-509322.final_project`, declared in `models/staging/sources.yml`. dbt reads them across projects and builds into `project-d3912573-b8f3-4203-b7f.dbt_marwan_m3`.

| Table | Rows | Content |
|---|---|---|
| fp_customers | 200 | customers, location, loyalty tier |
| fp_restaurants | 42 | restaurants, cuisine, commission rate |
| fp_drivers | 30 | drivers, vehicle, region |
| fp_menu_items | 214 | menu items and prices |
| fp_orders | 5,011 | one row per raw order line |

## 3. Dimensional model
- **Business process:** customer food orders.
- **Grain:** one row per menu item line on a customer order (`fct_order_lines`, 5,008 rows). Tip is recorded once per order, so it has its own fact, `fct_orders` (2,600 rows); at line grain, tips would sum to $11,233 instead of $5,831.50.
- **Dimensions:** dim_customer, dim_restaurant, dim_driver, dim_menu_item, dim_date, dim_order_profile (junk dimension: payment method and order status).
- **Degenerate dimensions:** order_id and line_no. order_datetime stays on the fact as a timestamp for hour-level analysis; the date itself is in dim_date.

**Star vs my Milestone 1 normalized design.** I weighed my Milestone 1 normalized design against a star schema. The star gains fewer joins and simpler queries, because each dimension is one wide table. It costs repeated values, such as cuisine on every menu item, plus rebuild work at load time. The normalized design stores each value once, so an update happens in one place, but every report needs many joins. MetroEats mostly reads and analyzes its orders, so the star fits better.

**Hardest decision: two fact tables vs splitting tip across lines.** The hardest decision was whether to split each tip across its order lines or keep two fact tables. Splitting would keep one fact table, but the data has no rule for dividing a tip across items, so any split would be invented. I chose two fact tables: tip stays accurate ($5,831.50 instead of $11,233), but analysts must use fct_orders for tip and cannot analyze tip by menu item.

![Star schema ERD](dashboard/ALY6600_M4_Star_Schema_ERD.png)

Labels: (NK) natural key, (DD) degenerate dimension, (SCD) Type 2 admin column, (T2) Type 2 tracked attribute; lines run from each fact (many) to a dimension (one).

## 4. SCD decisions
| Dimension | Attribute | Type | Reason |
|---|---|---|---|
| dim_customer | customer_id, signup_date | 0 | identity and a fixed fact |
| dim_customer | first_name, last_name, email | 1 | corrections only; taken from stg_customers |
| dim_customer | zip, city, state, loyalty_tier | 2 | revenue by city or tier must stay where it was earned (customer 5 moved Austin → Denver; his 9 orders still count under Austin) |
| dim_restaurant | restaurant_id | 0 | identity |
| dim_restaurant | name, cuisine, zip, city, state, activity_status | 1 | corrections only; taken from stg_restaurants |
| dim_restaurant | commission_rate | 2 | fct_order_lines is rebuilt on every run and recalculates commission from the joined rate; Type 1 would restate all past commission |
| dim_driver | driver_id, hire_date | 0 | identity and a fixed fact |
| dim_driver | driver_name, vehicle_type, region, employment_status | 1 | current state is enough |
| dim_menu_item | item_id | 0 | identity |
| dim_menu_item | other attributes | 1 | corrections; the price actually paid is on the fact (unit_price) |
| dim_date, dim_order_profile | all | 0 | never change |

Type 2 is built with dbt snapshots using the check strategy, because the source tables have no updated_at column. Each fact row finds its version with a point-in-time join: the order date must fall BETWEEN effective_date AND expiration_date. The first version starts on 1900-01-01, because the snapshots began after every order was placed and 7 orders predate the customer's signup. Current versions end on 9999-12-31, so the BETWEEN join still finds them.

## 5. dbt pipeline and DAG
- **staging** (views): one model per source; cleaning only, so every later model uses the same cleaned values.
- **intermediate** (views): removes the 3 duplicate order lines, rolls lines up to orders, flattens restaurants into menu items; these steps are shared by several marts, so they run once.
- **snapshots:** `snap_customers`, `snap_restaurants`; they read staging, so they track cleaned values rather than raw spelling differences.
- **marts** (tables): 6 dimensions, 2 facts; materialized as tables so the dashboard reads them quickly.

![dbt lineage](dashboard/lineage.png)

## 6. Testing strategy
20 tests, each annotated in YAML with what breaks if it fails:
- unique and not_null on surrogate keys: a duplicate key would match fact rows twice and double revenue, and a missing key would drop orders.
- not_null on every foreign key in fct_order_lines and on restaurant_key in fct_orders: a failed lookup would silently drop the line from date, restaurant, driver or status reports.
- accepted_values on order_status and is_current: an unexpected value would disappear from 'Delivered' and current-state filters.
- relationships from fct_order_lines to dim_customer: every customer_key must exist in dim_customer.
- Three singular tests: net_line_amount is never negative, and there is exactly one current version per customer and per restaurant.

![dbt test results](dashboard/dbt_test_20_pass.png)

## 7. Dashboard
Power BI, built only on the star schema (`dashboard/ALY6600_M4_Dashboard_Alassane.pbix`, PDF alongside). Report filters: delivered orders, quantity-99 lines excluded, January 2024 to January 2025. The three pages build one story: how revenue moves, where it is concentrated, and whether loyalty drives repeat orders. Each page has city and cuisine slicers and a takeaway with an action.

| Page | Business question | Finding |
|---|---|---|
| Revenue trend | How is trusted revenue moving month to month? | peak August 2024 (8,041), low June (5,720) |
| Restaurant concentration | Which cuisines depend on a single restaurant? | BBQ, Sushi and Salads each get over half their revenue from one restaurant |
| Loyalty and frequency | Do higher loyalty tiers order more often? | Gold 10.97 orders per customer vs Bronze 11.58 |

**Highlighted insight:** higher loyalty tiers do not order more often. Two independent measures agree: Gold customers wait 32.8 days between orders vs 30.1 for Bronze (Milestone 3), and place 10.97 orders each vs 11.58 (this dashboard). The gap is small, but it suggests the tier rewards are not encouraging frequency, so MetroEats should test a frequency-based reward.

![Page 1](dashboard/dashboard_page1_revenue_trend.png)
![Page 2](dashboard/dashboard_page2_restaurant_concentration.png)
![Page 3](dashboard/dashboard_page3_loyalty_frequency.png)

## 8. Assumptions and limitations
These are the real weaknesses of the project and what each one means for the numbers:
- Type 2 history starts with the snapshots (December 2026); a rate or address that changed before then can't be recovered.
- Quantity-99 lines (47.1% of raw revenue) are flagged, not confirmed; if some are real, trusted revenue is understated.
- ROW_NUMBER surrogate keys renumber on every rebuild; the facts are rebuilt in the same run, but keys can't be stored outside the warehouse.
- dim_date holds only days with orders, so empty days can't show as zero.
- 460 orders have no tip (NULL).
- 51 orders are dated before the driver's hire date and 7 before the customer's signup date; they are kept.
- The data ends on 4 February 2025; the dashboard excludes the partial February, so its shares differ slightly from Milestone 2 and 3.
- Customer 5's move was a simulated change to demonstrate Type 2.
- Orders per customer divides by all customers in a tier, including those with no delivered orders.

## 9. Repository contents
| Path | What it holds |
|---|---|
| `models/staging/` | sources.yml, staging.yml and one stg_ model per source table |
| `models/intermediate/` | int_order_lines, int_orders, int_menu_items |
| `models/marts/` | 6 dimensions, 2 facts and marts.yml (tests and annotations) |
| `snapshots/` | snap_customers, snap_restaurants |
| `tests/` | 3 singular tests and tests.yml (their annotations) |
| `dashboard/` | Power BI file, PDF export, ERD and screenshots |

## 10. Setup
1. Clone the repo and connect it to a dbt Cloud project. (With dbt Core: install `dbt-bigquery` and create a profile named `default` in your own `profiles.yml`.)
2. Connect to BigQuery with your own credentials; never commit a key file.
3. Get read access to `lab1-509322.final_project`, or copy the five tables and change `database` and `schema` in `models/staging/sources.yml`.
4. In both files in `snapshots/`, change `target_schema='dbt_marwan_m3'` to your own dataset.
5. Run in this order: `dbt run --select stg_customers stg_restaurants`, then `dbt snapshot`, `dbt run`, `dbt test` (20 tests should pass).
6. Dashboard: open the `.pbix` in Power BI Desktop and sign in with Google when asked. It reads from `project-d3912573-b8f3-4203-b7f.dbt_marwan_m3`; to use your own build, open **Transform data** and change the project and dataset in each of the 8 queries' **Source/Navigation** steps. Without BigQuery access, use the PDF.
