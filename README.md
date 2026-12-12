# aly6600-milestone3
MetroEats star schema for ALY6600 Final Project Milestone 3, built with dbt Cloud on BigQuery.

## Data
- Source: `lab1-509322.final_project`, five raw tables (`fp_customers`, `fp_drivers`, `fp_restaurants`, `fp_menu_items`, `fp_orders`), declared in `models/staging/sources.yml`.
- dbt builds into the `dbt_marwan_m3` dataset.

## Layers
- **staging** (views): one model per source table; cleans, renames and casts only.
- **intermediate** (views): removes duplicate order lines, rolls lines up to orders, and flattens restaurants into menu items.
- **snapshots**: `snap_customers`, SCD Type 2 with the check strategy on zip, city, state and loyalty_tier.
- **marts** (tables): `dim_customer`, `dim_restaurant`, `dim_driver`, `dim_menu_item`, `dim_date`, `dim_order_profile`, `fct_order_lines` (one row per order line) and `fct_orders` (one row per order).

## Tests
12 tests in `models/staging/staging.yml`, `models/marts/marts.yml` and `tests/`, each annotated with why it matters.

## How to run (in this order)
1. `dbt run --select stg_customers`
2. `dbt snapshot`
3. `dbt run`
4. `dbt test`
