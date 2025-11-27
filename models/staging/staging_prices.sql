
-- staging_prices Table -- 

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
        WHEN LOWER(TRIM(element)) LIKE '%lcu%' THEN 'LCU'
        WHEN LOWER(TRIM(element)) LIKE '%usd%' THEN 'USD'
        WHEN LOWER(TRIM(element)) LIKE '%slc%' THEN 'SLC'
    END AS price_indicator , 
     year , 
     unit , 
     value 
FROM {{ source('raw' , 'PRICES_DATA') }}
WHERE year > 2013 AND value > 0 AND LOWER(TRIM(element)) NOT LIKE '%index%'


