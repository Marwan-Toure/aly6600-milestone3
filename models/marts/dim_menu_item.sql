{{ config(materialized='table') }}

-- One row per menu item (214 rows), with the restaurant level flattened in.
SELECT
  ROW_NUMBER() OVER (ORDER BY item_id) AS menu_item_key,
  item_id,
  item_name,
  item_category,
  base_price,
  restaurant_name,
  cuisine
FROM {{ ref('int_menu_items') }}