-- One row per order: the main table for the dashboard.
select
    o.order_id,
    c.customer_unique_id,
    c.customer_state,
    o.order_status,
    o.purchased_at,
    cast(o.purchased_at as date) as order_date,
    cast({{ dbt.date_trunc('month', 'o.purchased_at') }} as date) as order_month,
    coalesce(p.payment_value, 0) as payment_value,
    coalesce(i.item_count, 0) as item_count,
    coalesce(i.item_revenue, 0) as item_revenue,
    coalesce(i.freight_value, 0) as freight_value,
    r.review_score,
    case when o.order_status = 'delivered'
        then {{ dbt.datediff('o.purchased_at', 'o.delivered_at', 'day') }}
    end as delivery_days,
    case when o.order_status = 'delivered' and o.delivered_at is not null
        then cast(o.delivered_at as date) > cast(o.estimated_delivery_at as date)
    end as is_late
from {{ ref('stg_orders') }} as o
join {{ ref('stg_customers') }} as c
    on o.customer_id = c.customer_id
left join {{ ref('int_order_payments') }} as p
    on o.order_id = p.order_id
left join {{ ref('int_order_items') }} as i
    on o.order_id = i.order_id
left join {{ ref('int_order_reviews') }} as r
    on o.order_id = r.order_id
