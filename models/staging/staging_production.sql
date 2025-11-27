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
     element_code AS production_indicator_id , 
     element AS production_indicator, 
     year , 
      CASE
        WHEN unit = 'No' THEN 'An'
        Else unit
    END AS unit , 
     value 
FROM {{ source('raw' , 'PRODUCTION_DATA') }}
WHERE year > 2013 AND value IS NOT NULL AND value > 0 