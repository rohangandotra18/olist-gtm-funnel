select
    order_id,
    customer_id,
    order_status,
    cast(order_purchase_timestamp as timestamp)         as purchased_at,
    order_status not in ('canceled', 'unavailable')     as is_valid_order
from {{ source('olist', 'olist_orders_dataset') }}
