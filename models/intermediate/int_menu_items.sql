-- One row per menu item (214 rows). Adds the restaurant's name and cuisine
-- so dim_menu_item carries the restaurant level flattened, not snowflaked
-- (Module 10: hierarchies are flattened into the dimension).
SELECT
  m.item_id,
  m.item_name,
  m.item_category,
  m.base_price,
  r.restaurant_name,
  r.cuisine
FROM {{ ref('stg_menu_items') }} AS m
INNER JOIN {{ ref('stg_restaurants') }} AS r
  ON m.restaurant_id = r.restaurant_id