{{ config(materialized='table') }}

SELECT 
    p.product_id,
    p.product_name,
    p.production_indicator_name,
    p.year,
    p.standardized_unit,
    SUM(p.year_production_value) AS production_value,
    SUM(p.cumulative_production_value) AS cumulative_production,
    
    -- YoY Growth
    LAG(SUM(p.year_production_value)) OVER (
        PARTITION BY p.product_id, p.production_indicator_name 
        ORDER BY p.year
    ) AS prev_year_value,
    
    CASE 
        WHEN LAG(SUM(p.year_production_value)) OVER (
            PARTITION BY p.product_id, p.production_indicator_name 
            ORDER BY p.year
        ) > 0 THEN
            ((SUM(p.year_production_value) - LAG(SUM(p.year_production_value)) OVER (
                PARTITION BY p.product_id, p.production_indicator_name 
                ORDER BY p.year
            )) / LAG(SUM(p.year_production_value)) OVER (
                PARTITION BY p.product_id, p.production_indicator_name 
                ORDER BY p.year
            )) * 100
        ELSE NULL
    END AS yoy_growth_percentage

FROM {{ ref('fact_production') }} p
WHERE p.country = 'Egypt'
GROUP BY 
    p.product_id,
    p.product_name,
    p.production_indicator_name,
    p.year,
    p.standardized_unit
ORDER BY p.year, p.product_name, p.production_indicator_name