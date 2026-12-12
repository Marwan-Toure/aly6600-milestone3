{{ config(materialized='table') }}

-- One row per customer VERSION (SCD Type 2), built from snap_customers.
-- dbt marks the current version with dbt_valid_to = NULL (Module 13,
-- slide 53); this model turns that into the Module 12 columns.
WITH versions AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY customer_id
      ORDER BY dbt_valid_from
    ) AS version_number
  FROM {{ ref('snap_customers') }}
)
SELECT
  ROW_NUMBER() OVER (ORDER BY customer_id, dbt_valid_from) AS customer_key,
  customer_id,
  first_name,
  last_name,
  email,
  zip,
  city,
  state,
  loyalty_tier,
  signup_date,
  -- The first version starts early because 7 orders predate the
  -- customer's signup date (Milestone 1, query 5.18)
  CASE
    WHEN version_number = 1 THEN DATE '1900-01-01'
    ELSE DATE(dbt_valid_from)
  END AS effective_date,
  -- 9999-12-31, not NULL, so BETWEEN keeps current rows (Module 12)
  CASE
    WHEN dbt_valid_to IS NULL THEN DATE '9999-12-31'
    ELSE DATE_SUB(DATE(dbt_valid_to), INTERVAL 1 DAY)
  END AS expiration_date,
  CASE
    WHEN dbt_valid_to IS NULL THEN 'Y'
    ELSE 'N'
  END AS is_current
FROM versions