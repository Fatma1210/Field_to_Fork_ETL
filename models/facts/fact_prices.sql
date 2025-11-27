-- fact prices table -- 

{{ config(materialized='table') }}

SELECT
    country_id,
    country,
    product_id,
    product_name,
    price_indicator,   -- LCU, USD, SLC
    year,
    AVG(value) AS avg_price_value
FROM {{ ref('staging_prices') }}
WHERE value > 0
GROUP BY 1,2,3,4,5,6
