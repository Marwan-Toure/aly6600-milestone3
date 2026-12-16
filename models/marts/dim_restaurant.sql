{{ config(materialized='table') }}

-- One row per restaurant version (42 rows until a rate changes).
-- commission_rate is Type 2 because fct_order_lines is rebuilt on every run
-- and recalculates commission from the rate it joins to.
-- Name, cuisine, location and status are Type 1, so they come from
-- stg_restaurants and a correction overwrites every version.
-- Restaurants 41 and 42 are probable duplicates with no orders (Milestone 1,
-- query 3.6); they are kept because a dimension may hold members with no facts yet.
WITH versions AS (
  SELECT
    restaurant_id,
    commission_rate,
    dbt_valid_from,
    dbt_valid_to,
    ROW_NUMBER() OVER (
      PARTITION BY restaurant_id
      ORDER BY dbt_valid_from
    ) AS version_number
  FROM {{ ref('snap_restaurants') }}
)
SELECT
  ROW_NUMBER() OVER (ORDER BY v.restaurant_id, v.dbt_valid_from) AS restaurant_key,
  v.restaurant_id,
  s.restaurant_name,
  s.cuisine,
  s.zip,
  s.city,
  s.state,
  v.commission_rate,
  s.activity_status,
  CASE
    WHEN v.version_number = 1 THEN DATE '1900-01-01'
    ELSE DATE(v.dbt_valid_from)
  END AS effective_date,
  CASE
    WHEN v.dbt_valid_to IS NULL THEN DATE '9999-12-31'
    ELSE DATE_SUB(DATE(v.dbt_valid_to), INTERVAL 1 DAY)
  END AS expiration_date,
  CASE
    WHEN v.dbt_valid_to IS NULL THEN 'Y'
    ELSE 'N'
  END AS is_current
FROM versions AS v
LEFT JOIN {{ ref('stg_restaurants') }} AS s
  ON v.restaurant_id = s.restaurant_id