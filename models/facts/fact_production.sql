-- fact production tables -- 

{{ config(materialized='table') }}

WITH standardized AS (

    SELECT
        country_id,
        country,
        product_id,
        product_name,
        production_indicator AS production_indicator_name,
        year,

        -- Keep original unit
        unit AS original_unit,

        -- Standardized unit categories
        CASE
            WHEN unit IN ('An', 'No', '1000 An', '1000 No') THEN 'animals'
            WHEN unit IN ('kg', 'g', 'kg/An') THEN 'kg'
            WHEN unit = 'g/An' THEN 'kg'
            WHEN unit IN ('t', 'tonnes') THEN 'kg'
            WHEN unit IN ('Ha', 'ha', '1000 Ha') THEN 'hectares'
            WHEN unit = 'kg/ha' THEN 'kg_per_hectare'
            WHEN unit = 'No/An' THEN 'count_per_animal'
            ELSE 'unknown'
        END AS standardized_unit,

        -- Convert numeric value into standardized_value
        CASE
            WHEN unit IN ('An', 'No') THEN value
            WHEN unit IN ('1000 An', '1000 No') THEN value * 1000

            WHEN unit = 'kg' THEN value
            WHEN unit = 'g' THEN value / 1000
            WHEN unit = 'kg/An' THEN value
            WHEN unit = 'g/An' THEN value / 1000
            WHEN unit IN ('t', 'tonnes') THEN value * 1000

            WHEN unit IN ('Ha', 'ha') THEN value
            WHEN unit = '1000 Ha' THEN value * 1000

            WHEN unit = 'kg/ha' THEN value
            WHEN unit = 'No/An' THEN value

            ELSE NULL
        END AS standardized_value

    FROM {{ ref('staging_production') }}
    WHERE value > 0
),

aggregated AS (
    SELECT
        country_id,
        country,
        product_id,
        product_name,
        production_indicator_name,
        year,
        original_unit,
        standardized_unit,
        SUM(standardized_value) AS year_production_value
    FROM standardized
    GROUP BY 1,2,3,4,5,6,7,8
)

SELECT
    *,
    SUM(year_production_value) OVER (
        PARTITION BY country_id, product_id, production_indicator_name, standardized_unit
        ORDER BY year
        ROWS UNBOUNDED PRECEDING
    ) AS cumulative_production_value
FROM aggregated
