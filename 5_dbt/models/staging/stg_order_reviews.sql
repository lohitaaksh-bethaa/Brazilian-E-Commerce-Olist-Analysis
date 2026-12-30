-- One row per review and order.
select
    {{ clean_text('review_id') }} as review_id,
    {{ clean_text('order_id') }} as order_id,
    cast(review_score as integer) as review_score,
    {{ parse_ts('review_answer_timestamp') }} as answered_at
from {{ source('olist_raw', 'order_reviews') }}
