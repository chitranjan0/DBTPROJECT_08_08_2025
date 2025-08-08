{{ config(
    materialized='incremental',
    incremental_strategy='append',
    tags=["raw_customer"]
) }}

select *
from {{source('RAW','STORE')}}
where 1 = 1
{% if is_incremental() %}
and S_STORE_SK > (
    select coalesce(max(S_STORE_SK), 0)
    from {{ this }}
)
{% endif %}
