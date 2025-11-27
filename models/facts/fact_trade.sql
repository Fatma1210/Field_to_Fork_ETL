-- fact_trade table -- 

{{ config(materialized='table') }}

WITH base AS (
    SELECT
        country_id,
        country,
        product_id,
        product_name,
        trade_type,
        year,
        unit AS original_unit,
        value AS trade_value,

        -- standardize unit
        CASE
            WHEN unit IN ('mg', 'g', 'μg', 't', 'tonnes') THEN 'kg'
            WHEN unit IN ('An', 'No', '1000 An') THEN 'animals'
            WHEN unit = '1000 USD' THEN 'usd'
            WHEN unit = 'Kcal' THEN 'kcal'
            ELSE 'unknown'
        END AS standardized_unit,

        -- convert value into standardized unit
        CASE
            WHEN unit = 'mg' THEN value / 1e6
            WHEN unit = 'g' THEN value / 1e3
            WHEN unit = 'μg' THEN value / 1e9
            WHEN unit IN ('t', 'tonnes') THEN value * 1000

            WHEN unit IN ('An', 'No') THEN value
            WHEN unit = '1000 An' THEN value * 1000

            WHEN unit = '1000 USD' THEN value * 1000

            WHEN unit = 'Kcal' THEN value

            ELSE NULL
        END AS standardized_value

    FROM {{ ref('staging_trade') }}
    WHERE value > 0
),

agg AS (
    SELECT
        country_id,
        country,
        product_id,
        product_name,
        trade_type,
        year,
        original_unit,
        standardized_unit,
        SUM(standardized_value) AS trade_value
    FROM base
    GROUP BY 1,2,3,4,5,6,7,8
)

SELECT
    *,
    SUM(trade_value) OVER (
        PARTITION BY country_id, product_id, trade_type, standardized_unit
        ORDER BY year
        ROWS UNBOUNDED PRECEDING
    ) AS cumulative_trade_value
FROM agg
