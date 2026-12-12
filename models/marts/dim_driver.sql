{{ config(materialized='table') }}

-- One row per driver (30 rows), Type 1; hire_date is Type 0.
SELECT
  ROW_NUMBER() OVER (ORDER BY driver_id) AS driver_key,
  driver_id,
  driver_name,
  vehicle_type,
  region,
  hire_date,
  employment_status
FROM {{ ref('stg_drivers') }}