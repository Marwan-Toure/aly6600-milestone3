-- One row per customer (200 rows), cleaned from fp_customers.
-- Names are trimmed and a missing email is labelled; no rows are removed.
SELECT
  customer_id,
  TRIM(first_name)                AS first_name,
  TRIM(last_name)                 AS last_name,
  COALESCE(email, 'Not provided') AS email,
  phone,
  zip,
  city,
  state,
  loyalty_tier,
  CAST(signup_date AS DATE)       AS signup_date
FROM {{ source('metroeats', 'fp_customers') }}