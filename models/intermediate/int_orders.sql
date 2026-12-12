-- One row per order (2,600 rows), rolled up from int_order_lines.
-- Tip is taken with MAX because it repeats on every line: summing it would
-- give $11,233 instead of $5,831.50 (Milestone 1, query 5.14).
-- MAX skips NULLs, so an order with no recorded tip stays NULL.
SELECT
  order_id,
  order_datetime,
  customer_id,
  restaurant_id,
  driver_id,
  payment_method,
  order_status,
  COUNT(*)                                             AS line_count,
  SUM(quantity)                                        AS item_quantity,
  SUM(line_amount)                                     AS order_amount,
  SUM(discount_amount)                                 AS discount_amount,
  MAX(tip)                                             AS tip_amount,
  SUM(CASE WHEN is_quantity_suspect THEN 1 ELSE 0 END) AS suspect_line_count
FROM {{ ref('int_order_lines') }}
GROUP BY
  order_id,
  order_datetime,
  customer_id,
  restaurant_id,
  driver_id,
  payment_method,
  order_status