{{ config(materialized='table') }}

WITH egypt_trade_detail AS (
    SELECT 
        year,
        product_id,
        product_name,
        trade_type,
        SUM(trade_value) AS total_value
    FROM {{ ref('fact_trade') }}
    WHERE country = 'Egypt'
    GROUP BY year, product_id, product_name, trade_type
)

SELECT 
    year,
    product_id,
    product_name,
    SUM(CASE WHEN trade_type = 'Export' THEN total_value ELSE 0 END) AS export_value,
    SUM(CASE WHEN trade_type = 'Import' THEN total_value ELSE 0 END) AS import_value,
    SUM(CASE WHEN trade_type = 'Export' THEN total_value ELSE -total_value END) AS net_trade_value,
    
    -- Self-sufficiency ratio (production vs import)
    RANK() OVER (PARTITION BY year ORDER BY 
        SUM(CASE WHEN trade_type = 'Export' THEN total_value ELSE -total_value END) DESC
    ) AS product_rank_by_year

FROM egypt_trade_detail
GROUP BY year, product_id, product_name
ORDER BY year DESC, net_trade_value DESC
