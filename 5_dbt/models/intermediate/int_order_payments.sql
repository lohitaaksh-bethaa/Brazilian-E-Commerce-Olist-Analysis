-- Payments rolled up to one row per order, BEFORE any join to orders.
-- Joining first would repeat the order once per payment and inflate counts.
select
    order_id,
    sum(payment_value) as payment_value,
    count(*) as payment_count,
    max(installments) as max_installments
from {{ ref('stg_order_payments') }}
group by order_id
