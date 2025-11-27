{% snapshot fact_production_snapshot %}

{{
    config(
        target_schema='snapshots',
        strategy='check',
        unique_key="country_id || '-' || country || '-' || product_id || '-' || product_name || '-' || production_indicator_name || '-' || year || '-' || original_unit || '-' || standardized_unit || '-' || year_production_value || '-' || cumulative_production_value",
        check_cols='all'
    )
}}

SELECT *
FROM {{ ref('fact_production') }}

{% endsnapshot %}
