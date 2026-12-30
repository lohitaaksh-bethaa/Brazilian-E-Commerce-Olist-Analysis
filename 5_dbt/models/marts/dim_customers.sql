-- One row per real person, with RFM (recency, frequency, monetary) segments.
with customer_orders as (
    select
        customer_unique_id,
        min(order_date) as first_order_date,
        max(order_date) as last_order_date,
        count(*) as order_count,
        sum(payment_value) as lifetime_value
    from {{ ref('fct_orders') }}
    group by customer_unique_id
),

latest_state as (
    select customer_unique_id, customer_state
    from {{ ref('fct_orders') }}
    qualify row_number() over (
        partition by customer_unique_id
        order by purchased_at desc, order_id
    ) = 1
),

scored as (
    select
        co.*,
        {{ dbt.datediff('co.last_order_date', '(select max(order_date) from ' ~ ref('fct_orders') ~ ')', 'day') }} as recency_days,
        ntile(4) over (order by co.last_order_date, co.customer_unique_id) as r_score,
        -- 97% of customers ordered once, so quartiles would split them at random.
        case when co.order_count >= 3 then 4 when co.order_count = 2 then 3 else 1 end as f_score,
        ntile(4) over (order by co.lifetime_value, co.customer_unique_id) as m_score
    from customer_orders as co
)

select
    s.customer_unique_id,
    l.customer_state,
    s.first_order_date,
    s.last_order_date,
    s.order_count,
    s.lifetime_value,
    s.recency_days,
    s.r_score,
    s.f_score,
    s.m_score,
    s.order_count > 1 as is_repeat_customer,
    case
        when s.r_score = 4 and s.f_score = 4 then 'Champions'
        when s.r_score >= 3 and s.f_score >= 3 then 'Loyal Customers'
        when s.r_score >= 3 then 'Recent One-Time'
        when s.f_score >= 3 then 'Lapsed Repeat'
        else 'Lapsed One-Time'
    end as customer_segment
from scored as s
join latest_state as l
    on s.customer_unique_id = l.customer_unique_id
