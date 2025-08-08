{{ config(
    materialized='incremental',
    incremental_strategy='append',
    tags=["raw_customer"]
) }}

select *
from {{source('RAW','ITEM')}}
where 1 = 1
{% if is_incremental() %}
and I_ITEM_SK > (
    select coalesce(max(I_ITEM_SK), 0)
    from {{ this }}
)
{% endif %}
