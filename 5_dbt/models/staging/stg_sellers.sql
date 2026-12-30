select
    {{ clean_text('seller_id') }} as seller_id,
    {{ clean_text('seller_city') }} as seller_city,
    {{ clean_text('seller_state') }} as seller_state
from {{ source('olist_raw', 'sellers') }}
