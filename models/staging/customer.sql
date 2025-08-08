{{ config(
    materialized='incremental',
    incremental_strategy='append',
    tags=["raw_customer"]
) }}

select * 
from {{source('RAW','CUSTOMER')}}
where 1 = 1
{% if is_incremental() %}
and c_customer_sk > (
    select coalesce(max(c_customer_sk), 0)
    from {{ this }}
)
{% endif %}
