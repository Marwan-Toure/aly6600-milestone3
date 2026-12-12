-- One row per raw order line (5,011 rows), cleaned from fp_orders.
-- Decodes payment method and status into one spelling each (Milestone 1,
-- query 5.9). The customer, restaurant and item descriptions copied onto
-- every line are not kept: the dimensions take them from the master tables.
-- Duplicate rows are removed later, in int_order_lines.
SELECT
  order_id,
  CAST(order_datetime AS DATETIME) AS order_datetime,
  customer_id,
  restaurant_id,
  driver_id,
  item_id,
  unit_price,
  quantity,
  discount,
  tip,
  CASE
    WHEN LOWER(TRIM(payment_method)) = 'card'      THEN 'Card'
    WHEN LOWER(TRIM(payment_method)) = 'paypal'    THEN 'PayPal'
    WHEN LOWER(TRIM(payment_method)) = 'apple_pay' THEN 'Apple Pay'
    ELSE 'Unknown'
  END                              AS payment_method,
  CASE
    WHEN LOWER(TRIM(order_status)) = 'delivered' THEN 'Delivered'
    WHEN LOWER(TRIM(order_status)) = 'cancelled' THEN 'Cancelled'
    ELSE 'Unknown'
  END                              AS order_status
FROM {{ source('metroeats', 'fp_orders') }}