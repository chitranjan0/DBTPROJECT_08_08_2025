{{ config(
    materialized='incremental',
    incremental_strategy='append',
    tags=["raw_customer"]
) }}

select *,
ROW_NUMBER() OVER(ORDER BY INV_ITEM_SK ASC) AS rownum
from {{source('RAW','INVENTORY')}}
where 1 = 1
{% if is_incremental() %}
and rownum > (
    select coalesce(max(rownum), 0)
    from {{ this }}
)
{% endif %}
