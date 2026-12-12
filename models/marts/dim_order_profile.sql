{{ config(materialized='table') }}

-- Junk dimension: one row per payment method and order status combination.
-- DISTINCT runs in its own step first, because ROW_NUMBER in the same SELECT
-- would give every row a different number and DISTINCT would remove nothing.
WITH profiles AS (
  SELECT DISTINCT
    payment_method,
    order_status
  FROM {{ ref('int_orders') }}
)
SELECT
  ROW_NUMBER() OVER (ORDER BY payment_method, order_status) AS order_profile_key,
  payment_method,
  order_status
FROM profiles