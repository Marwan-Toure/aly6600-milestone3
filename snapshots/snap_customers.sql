{% snapshot snap_customers %}

{{ config(
    target_schema='dbt_marwan_m3',
    unique_key='customer_id',
    strategy='check',
    check_cols=['zip', 'city', 'state', 'loyalty_tier']
) }}

-- Watches the cleaned customers (Module 12's "silver" table).
-- fp_customers has no updated_at column, so the check strategy compares
-- these four columns instead of a timestamp.
SELECT * FROM {{ ref('stg_customers') }}

{% endsnapshot %}