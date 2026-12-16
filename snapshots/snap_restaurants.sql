{% snapshot snap_restaurants %}

{{ config(
    target_schema='dbt_marwan_m3',
    unique_key='restaurant_id',
    strategy='check',
    check_cols=['commission_rate']
) }}

-- Watches the cleaned restaurants. fp_restaurants has no updated_at column,
-- so the check strategy compares commission_rate instead. Only commission_rate
-- is watched because the other columns are Type 1 and are taken from
-- stg_restaurants in dim_restaurant.
SELECT * FROM {{ ref('stg_restaurants') }}

{% endsnapshot %}