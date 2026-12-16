{{ config(materialized='table') }}

-- Grain: one row per customer order (2,600 rows). Holds tip, which is an
-- order-level measure and would double-count at line grain.
-- order_amount has the same definition as SUM(line_amount) in
-- fct_order_lines, so totals agree across both facts (Module 10).
SELECT
  ROW_NUMBER() OVER (ORDER BY o.order_id) AS order_key,
  o.order_id,
  o.order_datetime,
  d.date_key,
  c.customer_key,
  r.restaurant_key,
  dr.driver_key,
  op.order_profile_key,
  o.line_count,
  o.item_quantity,
  o.order_amount,
  o.discount_amount,
  o.tip_amount,
  o.suspect_line_count,
  CASE
    WHEN DATE(o.order_datetime) < dr.hire_date THEN TRUE
    ELSE FALSE
  END AS is_before_driver_hire
FROM {{ ref('int_orders') }} AS o
LEFT JOIN {{ ref('dim_date') }} AS d
  ON DATE(o.order_datetime) = d.full_date
LEFT JOIN {{ ref('dim_customer') }} AS c
  ON o.customer_id = c.customer_id
  AND DATE(o.order_datetime) BETWEEN c.effective_date AND c.expiration_date
-- Point-in-time join: the restaurant version valid on the order date
LEFT JOIN {{ ref('dim_restaurant') }} AS r
  ON o.restaurant_id = r.restaurant_id
  AND DATE(o.order_datetime) BETWEEN r.effective_date AND r.expiration_date
LEFT JOIN {{ ref('dim_driver') }} AS dr
  ON o.driver_id = dr.driver_id
LEFT JOIN {{ ref('dim_order_profile') }} AS op
  ON o.payment_method = op.payment_method
  AND o.order_status = op.order_status