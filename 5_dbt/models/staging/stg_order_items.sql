-- One row per item in an order.
select
    {{ clean_text('order_id') }} as order_id,
    cast(order_item_id as integer) as order_item_number,
    {{ clean_text('product_id') }} as product_id,
    {{ clean_text('seller_id') }} as seller_id,
    cast(price as decimal(12, 2)) as item_price,
    cast(freight_value as decimal(12, 2)) as freight_value
from {{ source('olist_raw', 'order_items') }}
