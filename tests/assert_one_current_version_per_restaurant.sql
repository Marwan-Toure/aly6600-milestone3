SELECT
  restaurant_id,
  SUM(CASE WHEN is_current = 'Y' THEN 1 ELSE 0 END) AS current_versions
FROM {{ ref('dim_restaurant') }}
GROUP BY restaurant_id
HAVING SUM(CASE WHEN is_current = 'Y' THEN 1 ELSE 0 END) <> 1