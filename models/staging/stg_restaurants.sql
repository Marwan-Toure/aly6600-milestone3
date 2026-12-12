-- One row per restaurant (42 rows), cleaned from fp_restaurants.
-- Fixes the lower-case 'sushi' on restaurant 42 and the trailing space on
-- restaurant 41 (Milestone 1, query 3.5), and decodes is_active into a label.
SELECT
  restaurant_id,
  TRIM(restaurant_name) AS restaurant_name,
  CASE
    WHEN LOWER(TRIM(cuisine)) = 'sushi' THEN 'Sushi'
    ELSE TRIM(cuisine)
  END                   AS cuisine,
  zip,
  city,
  state,
  commission_rate,
  CASE
    WHEN is_active = 1 THEN 'Active'
    ELSE 'Inactive'
  END                   AS activity_status
FROM {{ source('metroeats', 'fp_restaurants') }}