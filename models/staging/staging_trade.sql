
-- staging_trade Table -- 

{{
    config(
        materialized='table',
    )
}}

SELECT
     area_code AS country_id, 
     area AS country, 
     item_code AS product_id, 
     item AS product_name, 
     CASE
        WHEN LOWER(element) LIKE '%import%' THEN 'Import'
        WHEN LOWER(element) LIKE '%export%' THEN 'Export'
    END AS trade_type ,
     year , 
     value ,
     unit 
FROM {{ source('raw' , 'TRADE_DATA') }}
WHERE year > 2013 AND value > 0 
