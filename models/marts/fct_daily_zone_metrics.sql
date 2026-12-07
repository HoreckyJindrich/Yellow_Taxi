
{{ config(
    materialized='table',
    engine='MergeTree()',
    order_by='(datum_jizdy, pickup_location_id)'
) }}

with
jizdy as (
    SELECT *
    from {{ ref('stg_nyc_yellow_taxi') }}
),

zony as (
    SELECT *
    FROM {{ ref('dim_zones') }}
)

SELECT
    j.datum_jizdy,
    j.pickup_location_id,
    z.borough,
    z.zone_name,

    count() AS celkem_jizd,
    round(sum(j.celkem_usd), 2) AS celkove_trzby_usd,
    round(avg(j.vzdalenost_mil), 2) AS prumerna_vzdalenost_mil,
    round(avg(j.dysko_usd), 2) AS prumerne_dysko_usd

from jizdy AS j

left join zony as z
    on j.pickup_location_id = z.location_id

group by
    j.datum_jizdy,
    j.pickup_location_id,
    z.borough,
    z.zone_name
