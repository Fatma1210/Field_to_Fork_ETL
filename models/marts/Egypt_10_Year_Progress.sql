{{ config(materialized='table') }}

WITH recent_years AS (
    SELECT DISTINCT year
    FROM {{ ref('fact_trade') }}
    WHERE country = 'Egypt'
    ORDER BY year DESC
    LIMIT 10
),

yearly_performance AS (
    SELECT 
        t.year,
        SUM(CASE WHEN t.trade_type = 'Export' THEN t.trade_value ELSE 0 END) AS total_export,
        SUM(CASE WHEN t.trade_type = 'Import' THEN t.trade_value ELSE 0 END) AS total_import,
        SUM(CASE WHEN t.trade_type = 'Export' THEN t.trade_value ELSE -t.trade_value END) AS trade_balance,
        COUNT(DISTINCT t.country) AS trading_partners_count,
        COUNT(DISTINCT t.product_id) AS products_traded_count
    FROM {{ ref('fact_trade') }} t
    INNER JOIN recent_years ry ON t.year = ry.year
    WHERE t.country = 'Egypt'
    GROUP BY t.year
),

ranked_years AS (
    SELECT 
        *,
        DENSE_RANK() OVER (ORDER BY year DESC) AS year_rank,
        RANK() OVER (ORDER BY trade_balance DESC) AS value_rank,
        
        -- YoY Growth
        LAG(total_export) OVER (ORDER BY year) AS prev_export,
        LAG(total_import) OVER (ORDER BY year) AS prev_import,
        LAG(trade_balance) OVER (ORDER BY year) AS prev_balance,
        
        -- Calculate growth rates
        CASE 
            WHEN LAG(total_export) OVER (ORDER BY year) > 0 
            THEN ((total_export - LAG(total_export) OVER (ORDER BY year)) / 
                  LAG(total_export) OVER (ORDER BY year)) * 100 
            ELSE NULL 
        END AS export_growth_rate,
        
        CASE 
            WHEN LAG(total_import) OVER (ORDER BY year) > 0 
            THEN ((total_import - LAG(total_import) OVER (ORDER BY year)) / 
                  LAG(total_import) OVER (ORDER BY year)) * 100 
            ELSE NULL 
        END AS import_growth_rate

    FROM yearly_performance
)

SELECT 
    year,
    year_rank,
    value_rank AS most_valuable_rank,
    total_export,
    total_import,
    trade_balance,
    trading_partners_count,
    products_traded_count,
    export_growth_rate,
    import_growth_rate,
    
    -- Moving averages (3-year)
    AVG(total_export) OVER (
        ORDER BY year 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS export_3yr_moving_avg,
    
    AVG(total_import) OVER (
        ORDER BY year 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS import_3yr_moving_avg,
    
    AVG(trade_balance) OVER (
        ORDER BY year 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS balance_3yr_moving_avg

FROM ranked_years
ORDER BY year DESC




