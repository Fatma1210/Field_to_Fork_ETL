{% snapshot fact_trade_snapshot %}

{{
    config(
        target_schema='snapshots',
        strategy='check',
        unique_key="country_id || '-' || country || '-' || product_id || '-' || trade_type || '-' || year || '-' || original_unit || '-' || standardized_unit || '-' || trade_value || '-' || cumulative_trade_value",
        check_cols='all'
    )
}}

SELECT *
FROM {{ ref('fact_trade') }}

{% endsnapshot %}
