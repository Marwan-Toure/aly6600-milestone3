{{ config(materialized='table') }}

-- One row per customer VERSION (SCD Type 2), built from snap_customers.
-- dbt marks the current version with dbt_valid_to = NULL (Module 13,
-- slide 53); this model turns that into the Module 12 columns.
-- Names and email (Type 1) come from stg_customers, because the snapshot
-- only watches the Type 2 columns (zip, city, state, loyalty_tier).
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
  ROW_NUMBER() OVER (ORDER BY v.customer_id, v.dbt_valid_from) AS customer_key,
  v.customer_id,
  s.first_name,
  s.last_name,
  s.email,
  v.zip,
  v.city,
  v.state,
  v.loyalty_tier,
  v.signup_date,
  -- The first version starts early because 7 orders predate the
  -- customer's signup date (Milestone 1, query 5.18)
  CASE
    WHEN v.version_number = 1 THEN DATE '1900-01-01'
    ELSE DATE(v.dbt_valid_from)
  END AS effective_date,
  -- 9999-12-31, not NULL, so BETWEEN keeps current rows (Module 12)
  CASE
    WHEN v.dbt_valid_to IS NULL THEN DATE '9999-12-31'
    ELSE DATE_SUB(DATE(v.dbt_valid_to), INTERVAL 1 DAY)
  END AS expiration_date,
  CASE
    WHEN v.dbt_valid_to IS NULL THEN 'Y'
    ELSE 'N'
  END AS is_current
FROM versions AS v
LEFT JOIN {{ ref('stg_customers') }} AS s
  ON v.customer_id = s.customer_id