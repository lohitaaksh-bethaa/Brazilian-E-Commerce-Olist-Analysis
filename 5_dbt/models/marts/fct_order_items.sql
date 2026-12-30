-- One row per item sold: product and seller analysis.
select
    i.order_id,
    i.order_item_number,
    i.product_id,
    i.seller_id,
    o.order_date,
    o.order_month,
    i.item_price,
    i.freight_value
from {{ ref('stg_order_items') }} as i
join {{ ref('fct_orders') }} as o
    on i.order_id = o.order_id
