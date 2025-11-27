{% snapshot fact_prices_snapshot %}

{{
    config(
        target_schema='snapshots',
        strategy='check',
        unique_key="country_id || '-' || country || '-' || product_id || '-' || product_name || '-' || price_indicator || '-' || year || '-' || avg_price_value",
        check_cols='all'
    )
}}

SELECT *
FROM {{ ref('fact_prices') }}

{% endsnapshot %}
