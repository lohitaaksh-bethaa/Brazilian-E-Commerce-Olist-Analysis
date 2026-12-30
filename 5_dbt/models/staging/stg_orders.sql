-- One row per order. Turns text dates into real timestamps.
select
    {{ clean_text('order_id') }} as order_id,
    {{ clean_text('customer_id') }} as customer_id,
    {{ clean_text('order_status') }} as order_status,
    {{ parse_ts('order_purchase_timestamp') }} as purchased_at,
    {{ parse_ts('order_approved_at') }} as approved_at,
    {{ parse_ts('order_delivered_carrier_date') }} as shipped_at,
    {{ parse_ts('order_delivered_customer_date') }} as delivered_at,
    {{ parse_ts('order_estimated_delivery_date') }} as estimated_delivery_at
from {{ source('olist_raw', 'orders') }}
