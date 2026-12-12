-- One row per driver (30 rows), cleaned from fp_drivers.
-- status is renamed employment_status so its meaning is clear later.
SELECT
  driver_id,
  TRIM(driver_name)       AS driver_name,
  vehicle_type,
  region,
  CAST(hire_date AS DATE) AS hire_date,
  status                  AS employment_status
FROM {{ source('metroeats', 'fp_drivers') }}