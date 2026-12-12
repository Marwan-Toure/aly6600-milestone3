-- One row per order line (5,008 rows). Removes the 3 duplicate rows found
-- in Milestone 1 (queries 5.8 and 5.8b), numbers the lines in each order
-- and calculates the line amounts used by fct_order_lines.
WITH distinct_lines AS (
  -- Casing was fixed in staging, so the case-only duplicate now matches too
  SELECT DISTINCT
    order_id,
    order_datetime,
    customer_id,
    restaurant_id,
    driver_id,
    item_id,
    unit_price,
    quantity,
    discount,
    tip,
    payment_method,
    order_status
  FROM {{ ref('stg_orders') }}
)
SELECT
  order_id,
  ROW_NUMBER() OVER (
    PARTITION BY order_id
    ORDER BY item_id, quantity, discount
  )                                             AS line_no,
  order_datetime,
  customer_id,
  restaurant_id,
  driver_id,
  item_id,
  payment_method,
  order_status,
  tip,
  quantity,
  unit_price,
  quantity * unit_price                         AS line_amount,
  COALESCE(discount, 0)                         AS discount_amount,
  quantity * unit_price - COALESCE(discount, 0) AS net_line_amount,
  CASE
    WHEN quantity = 99 THEN TRUE
    ELSE FALSE
  END                                           AS is_quantity_suspect
FROM distinct_lines