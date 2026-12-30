-- One row per payment. An order can have several (card + voucher).
select
    {{ clean_text('order_id') }} as order_id,
    cast(payment_sequential as integer) as payment_number,
    {{ clean_text('payment_type') }} as payment_type,
    cast(payment_installments as integer) as installments,
    cast(payment_value as decimal(12, 2)) as payment_value
from {{ source('olist_raw', 'order_payments') }}
