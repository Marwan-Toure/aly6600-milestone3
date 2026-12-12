{{ config(materialized='table') }}

-- One row per calendar day on which an order was placed.
-- date_key is the date written as a number, for example 20240115.
WITH order_dates AS (
  SELECT DISTINCT
    DATE(order_datetime) AS full_date
  FROM {{ ref('int_orders') }}
)
SELECT
  EXTRACT(YEAR FROM full_date) * 10000
    + EXTRACT(MONTH FROM full_date) * 100
    + EXTRACT(DAY FROM full_date)    AS date_key,
  full_date,
  EXTRACT(YEAR FROM full_date)       AS year,
  EXTRACT(QUARTER FROM full_date)    AS quarter,
  EXTRACT(MONTH FROM full_date)      AS month,
  CASE
    WHEN EXTRACT(MONTH FROM full_date) = 1  THEN 'January'
    WHEN EXTRACT(MONTH FROM full_date) = 2  THEN 'February'
    WHEN EXTRACT(MONTH FROM full_date) = 3  THEN 'March'
    WHEN EXTRACT(MONTH FROM full_date) = 4  THEN 'April'
    WHEN EXTRACT(MONTH FROM full_date) = 5  THEN 'May'
    WHEN EXTRACT(MONTH FROM full_date) = 6  THEN 'June'
    WHEN EXTRACT(MONTH FROM full_date) = 7  THEN 'July'
    WHEN EXTRACT(MONTH FROM full_date) = 8  THEN 'August'
    WHEN EXTRACT(MONTH FROM full_date) = 9  THEN 'September'
    WHEN EXTRACT(MONTH FROM full_date) = 10 THEN 'October'
    WHEN EXTRACT(MONTH FROM full_date) = 11 THEN 'November'
    ELSE 'December'
  END                                AS month_name,
  CASE
    WHEN EXTRACT(DAYOFWEEK FROM full_date) = 1 THEN 'Sunday'
    WHEN EXTRACT(DAYOFWEEK FROM full_date) = 2 THEN 'Monday'
    WHEN EXTRACT(DAYOFWEEK FROM full_date) = 3 THEN 'Tuesday'
    WHEN EXTRACT(DAYOFWEEK FROM full_date) = 4 THEN 'Wednesday'
    WHEN EXTRACT(DAYOFWEEK FROM full_date) = 5 THEN 'Thursday'
    WHEN EXTRACT(DAYOFWEEK FROM full_date) = 6 THEN 'Friday'
    ELSE 'Saturday'
  END                                AS day_of_week,
  CASE
    WHEN EXTRACT(DAYOFWEEK FROM full_date) IN (1, 7) THEN 'Weekend'
    ELSE 'Weekday'
  END                                AS day_type
FROM order_dates