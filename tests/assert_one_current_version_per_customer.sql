-- Every customer must have exactly one current version (row 11).
SELECT
  customer_id,
  SUM(CASE WHEN is_current = 'Y' THEN 1 ELSE 0 END) AS current_versions
FROM {{ ref('dim_customer') }}
GROUP BY customer_id
HAVING SUM(CASE WHEN is_current = 'Y' THEN 1 ELSE 0 END) <> 1