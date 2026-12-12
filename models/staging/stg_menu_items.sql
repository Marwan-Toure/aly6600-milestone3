-- One row per menu item (214 rows), cleaned from fp_menu_items.
-- Categories are already consistent in this table (Milestone 1, query 4.2).
SELECT
  item_id,
  restaurant_id,
  TRIM(item_name) AS item_name,
  item_category,
  base_price
FROM {{ source('metroeats', 'fp_menu_items') }}