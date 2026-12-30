-- Fails (returns a row) if any total in the marts differs from the raw data.
with checks as (
    select 'orders' as metric,
        (select count(*) from {{ source('olist_raw', 'orders') }}) as raw_value,
        (select count(*) from {{ ref('fct_orders') }}) as mart_value
    union all
    select 'items',
        (select count(*) from {{ source('olist_raw', 'order_items') }}),
        (select count(*) from {{ ref('fct_order_items') }})
    union all
    select 'payments',
        (select sum(cast(payment_value as decimal(12, 2))) from {{ source('olist_raw', 'order_payments') }}),
        (select sum(payment_value) from {{ ref('fct_orders') }})
    union all
    select 'item revenue',
        (select sum(cast(price as decimal(12, 2))) from {{ source('olist_raw', 'order_items') }}),
        (select sum(item_price) from {{ ref('fct_order_items') }})
)
select * from checks
where raw_value <> mart_value
