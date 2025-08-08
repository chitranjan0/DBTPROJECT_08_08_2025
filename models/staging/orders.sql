{{ config(
    materialized='incremental',
    incremental_strategy='append'
) }}

WITH CUSTOMERORDERS AS(
     SELECT cus.C_CUSTOMER_ID AS C_CUSTOMER_ID, CONCAT(cus.C_CUSTOMER_SK, ' ', cus.C_CUSTOMER_ID) AS CUSTOMERNAME, COUNT(ord.O_ORDERKEY) AS NO_OF_ORDERS
     FROM {{source('RAW','CUSTOMER')}} AS cus 
         JOIN {{source('RAW','ORDERS')}} AS ord
             on cus.C_CUSTOMER_SK = ord.O_CUSTKEY
     WHERE 1 = 1
     {% if is_incremental() %}
         and cus.c_customer_sk > (
             select coalesce(max(cus.c_customer_sk), 0)
             from {{ this }}
             )
     {% endif %}
     GROUP BY C_CUSTOMER_ID, CUSTOMERNAME ORDER BY NO_OF_ORDERS DESC)

 SELECT C_CUSTOMER_ID, CUSTOMERNAME, NO_OF_ORDERS 
 FROM CUSTOMERORDERS
