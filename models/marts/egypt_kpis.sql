{{ config(materialized='table') }}

WITH egypt_trade AS (
    SELECT 
        country_id,
        country,
        product_id,
        product_name,
        trade_type,
        year,
        trade_value,
        standardized_unit
    FROM {{ ref('fact_trade') }}
    WHERE country = 'Egypt'
),

egypt_production AS (
    SELECT 
        product_id,
        product_name,
        production_indicator_name,
        year,
        year_production_value,
        standardized_unit
    FROM {{ ref('fact_production') }}
    WHERE country = 'Egypt'
),

-- KPI 1 & 2: Top Import/Export Countries
top_trade_partners AS (
    SELECT 
        trade_type,
        country,
        SUM(trade_value) AS total_value,
        RANK() OVER (PARTITION BY trade_type ORDER BY SUM(trade_value) DESC) AS rank
    FROM {{ ref('fact_trade') }}
    WHERE country != 'Egypt'
    GROUP BY trade_type, country
),

-- KPI 3: Top Product Produced
top_produced AS (
    SELECT 
        product_name,
        SUM(year_production_value) AS total_production,
        RANK() OVER (ORDER BY SUM(year_production_value) DESC) AS rank
    FROM egypt_production
    WHERE production_indicator_name = 'Production'
    GROUP BY product_name
),

-- KPI 4 & 5: Top Export/Import Products
top_trade_products AS (
    SELECT 
        trade_type,
        product_name,
        SUM(trade_value) AS total_value,
        RANK() OVER (PARTITION BY trade_type ORDER BY SUM(trade_value) DESC) AS rank
    FROM egypt_trade
    GROUP BY trade_type, product_name
),

-- KPI 6: Most Valuable Year
top_year AS (
    SELECT 
        year,
        SUM(CASE WHEN trade_type = 'Export' THEN trade_value ELSE 0 END) AS export_value,
        SUM(CASE WHEN trade_type = 'Import' THEN trade_value ELSE 0 END) AS import_value,
        SUM(CASE WHEN trade_type = 'Export' THEN trade_value ELSE -trade_value END) AS net_trade_value,
        RANK() OVER (ORDER BY SUM(CASE WHEN trade_type = 'Export' THEN trade_value ELSE -trade_value END) DESC) AS rank
    FROM egypt_trade
    GROUP BY year
),

-- KPI 7: Highest Revenue Source
top_revenue_source AS (
    SELECT 
        'Export' AS revenue_type,
        country,
        product_name,
        SUM(trade_value) AS revenue,
        RANK() OVER (ORDER BY SUM(trade_value) DESC) AS rank
    FROM {{ ref('fact_trade') }}
    WHERE country = 'Egypt' AND trade_type = 'Export'
    GROUP BY country, product_name
)

SELECT 
    -- KPI 1: Top Import Partner
    (SELECT country FROM top_trade_partners WHERE trade_type = 'Import' AND rank = 1) AS top_import_country,
    (SELECT total_value FROM top_trade_partners WHERE trade_type = 'Import' AND rank = 1) AS top_import_value,
    
    -- KPI 2: Top Export Partner
    (SELECT country FROM top_trade_partners WHERE trade_type = 'Export' AND rank = 1) AS top_export_country,
    (SELECT total_value FROM top_trade_partners WHERE trade_type = 'Export' AND rank = 1) AS top_export_value,
    
    -- KPI 3: Top Produced Product
    (SELECT product_name FROM top_produced WHERE rank = 1) AS top_produced_product,
    (SELECT total_production FROM top_produced WHERE rank = 1) AS top_production_value,
    
    -- KPI 4: Top Export Product
    (SELECT product_name FROM top_trade_products WHERE trade_type = 'Export' AND rank = 1) AS top_export_product,
    (SELECT total_value FROM top_trade_products WHERE trade_type = 'Export' AND rank = 1) AS top_export_product_value,
    
    -- KPI 5: Top Import Product
    (SELECT product_name FROM top_trade_products WHERE trade_type = 'Import' AND rank = 1) AS top_import_product,
    (SELECT total_value FROM top_trade_products WHERE trade_type = 'Import' AND rank = 1) AS top_import_product_value,
    
    -- KPI 6: Most Valuable Year
    (SELECT year FROM top_year WHERE rank = 1) AS most_valuable_year,
    (SELECT net_trade_value FROM top_year WHERE rank = 1) AS most_valuable_year_net_value,
    
    -- KPI 7: Top Revenue Source
    (SELECT product_name FROM top_revenue_source WHERE rank = 1) AS highest_revenue_product,
    (SELECT revenue FROM top_revenue_source WHERE rank = 1) AS highest_revenue_value
