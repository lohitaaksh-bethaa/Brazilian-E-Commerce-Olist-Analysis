-- Falls back to the Portuguese name when there is no English one.
select
    {{ clean_text('p.product_id') }} as product_id,
    coalesce(
        {{ clean_text('t.product_category_name_english') }},
        {{ clean_text('p.product_category_name') }},
        'unknown'
    ) as category
from {{ source('olist_raw', 'products') }} as p
left join {{ source('olist_raw', 'category_translation') }} as t
    on {{ clean_text('p.product_category_name') }} = {{ clean_text('t.product_category_name') }}
