{{ config(materialized='table') }}

SELECT 
    t.year,
    t.country AS partner_country,
    t.trade_type,
    t.product_name,
    SUM(t.trade_value) AS trade_value,
    COUNT(DISTINCT t.product_id) AS products_count,
    
    -- Percentage of total trade for that year and type
    SUM(t.trade_value) / SUM(SUM(t.trade_value)) OVER (
        PARTITION BY t.year, t.trade_type
    ) * 100 AS percentage_of_total_trade

FROM {{ ref('fact_trade') }} t
WHERE t.country != 'Egypt'
    AND EXISTS (
        SELECT 1 FROM {{ ref('fact_trade') }} t2
        WHERE t2.country = 'Egypt'
        AND t2.year = t.year
        AND t2.trade_type = t.trade_type
    )
GROUP BY t.year, t.country, t.trade_type, t.product_name
ORDER BY t.year DESC, trade_value DESC