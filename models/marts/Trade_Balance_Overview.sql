{{ config(materialized='table') }}

SELECT 
    t.year,
    t.country AS partner_country,
    SUM(CASE WHEN t.trade_type = 'Export' THEN t.trade_value ELSE 0 END) AS exports_to_country,
    SUM(CASE WHEN t.trade_type = 'Import' THEN t.trade_value ELSE 0 END) AS imports_from_country,
    SUM(CASE WHEN t.trade_type = 'Export' THEN t.trade_value ELSE -t.trade_value END) AS trade_balance,
    
    CASE 
        WHEN SUM(CASE WHEN t.trade_type = 'Export' THEN t.trade_value ELSE -t.trade_value END) > 0 
        THEN 'Surplus'
        WHEN SUM(CASE WHEN t.trade_type = 'Export' THEN t.trade_value ELSE -t.trade_value END) < 0 
        THEN 'Deficit'
        ELSE 'Balanced'
    END AS trade_status

FROM {{ ref('fact_trade') }} t
WHERE t.country != 'Egypt'
    AND EXISTS (
        SELECT 1 FROM {{ ref('fact_trade') }} t2
        WHERE t2.country = 'Egypt' AND t2.year = t.year
    )
GROUP BY t.year, t.country
HAVING SUM(t.trade_value) > 0
ORDER BY t.year DESC, trade_balance DESC