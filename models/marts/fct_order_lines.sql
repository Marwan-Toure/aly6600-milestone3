{{ config(materialized='table') }}

-- Grain: one row per menu item line on a customer order (5,008 rows).
-- LEFT JOINs keep every line even if a key lookup fails, so the not_null
-- tests on the keys report the failure instead of rows silently vanishing.
SELECT
  ROW_NUMBER() OVER (ORDER BY l.order_id, l.line_no) AS order_line_key,
  l.order_id,
  l.line_no,
  d.date_key,
  c.customer_key,
  r.restaurant_key,
  dr.driver_key,
  mi.menu_item_key,
  op.order_profile_key,
  l.quantity,
  l.unit_price,
  l.line_amount,
  l.discount_amount,
  l.net_line_amount,
  ROUND(l.line_amount * r.commission_rate, 2) AS commission_amount,
  l.is_quantity_suspect
FROM {{ ref('int_order_lines') }} AS l
LEFT JOIN {{ ref('dim_date') }} AS d
  ON DATE(l.order_datetime) = d.full_date
-- Point-in-time join: the customer version valid on the order date
LEFT JOIN {{ ref('dim_customer') }} AS c
  ON l.customer_id = c.customer_id
  AND DATE(l.order_datetime) BETWEEN c.effective_date AND c.expiration_date
-- Point-in-time join: the restaurant version (and commission rate) valid on the order date
LEFT JOIN {{ ref('dim_restaurant') }} AS r
  ON l.restaurant_id = r.restaurant_id
  AND DATE(l.order_datetime) BETWEEN r.effective_date AND r.expiration_date
LEFT JOIN {{ ref('dim_driver') }} AS dr
  ON l.driver_id = dr.driver_id
LEFT JOIN {{ ref('dim_menu_item') }} AS mi
  ON l.item_id = mi.item_id
LEFT JOIN {{ ref('dim_order_profile') }} AS op
  ON l.payment_method = op.payment_method
  AND l.order_status = op.order_status