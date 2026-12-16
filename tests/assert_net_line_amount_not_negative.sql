SELECT
  order_id,
  line_no,
  line_amount,
  discount_amount,
  net_line_amount
FROM {{ ref('fct_order_lines') }}
WHERE net_line_amount < 0