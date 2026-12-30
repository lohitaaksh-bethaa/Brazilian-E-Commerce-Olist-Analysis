-- Some orders have several reviews. Keep the latest one.
select
    order_id,
    review_score
from {{ ref('stg_order_reviews') }}
qualify row_number() over (
    partition by order_id
    order by answered_at desc, review_id
) = 1
