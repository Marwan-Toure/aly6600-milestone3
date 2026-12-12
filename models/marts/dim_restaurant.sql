{{ config(materialized='table') }}

-- One row per restaurant (42 rows), Type 1. Restaurants 41 and 42 are
-- probable duplicates with no orders (Milestone 1, query 3.6); they are kept
-- because a dimension may hold members that have no facts yet.
SELECT
  ROW_NUMBER() OVER (ORDER BY restaurant_id) AS restaurant_key,
  restaurant_id,
  restaurant_name,
  cuisine,
  zip,
  city,
  state,
  commission_rate,
  activity_status
FROM {{ ref('stg_restaurants') }}