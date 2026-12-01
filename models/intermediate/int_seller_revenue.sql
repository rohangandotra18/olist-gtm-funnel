-- Post-close revenue for every seller that came through the funnel.
-- Orders data ends ~Oct 2018 while deals close through 2018, so late deals have
-- less than a full window of history: `days_observed` + `has_full_window` let
-- marts avoid comparing censored sellers with fully observed ones.
{% set window = var('revenue_window_days') %}

with deals as (
    select mql_id, seller_id, won_at from {{ ref('stg_closed_deals') }}
),

data_end as (
    select max(purchased_at) as data_end_at from {{ ref('stg_orders') }}
),

seller_sales as (
    select
        i.seller_id,
        o.purchased_at,
        o.order_id,
        i.price
    from {{ ref('stg_order_items') }} i
    join {{ ref('stg_orders') }} o using (order_id)
    where o.is_valid_order
)

select
    d.mql_id,
    d.seller_id,
    min(s.purchased_at)                                                   as first_sale_at,
    count(s.order_id) filter (
        where s.purchased_at < d.won_at + interval {{ window }} day) > 0  as activated_in_window,
    count(distinct s.order_id) filter (
        where s.purchased_at < d.won_at + interval {{ window }} day)      as orders_in_window,
    coalesce(sum(s.price) filter (
        where s.purchased_at < d.won_at + interval {{ window }} day), 0)  as gmv_in_window,
    date_diff('day', d.won_at, e.data_end_at)                  as days_observed,
    date_diff('day', d.won_at, e.data_end_at) >= {{ window }}  as has_full_window
from deals d
cross join data_end e
left join seller_sales s
    on s.seller_id = d.seller_id
   and s.purchased_at >= d.won_at
group by d.mql_id, d.seller_id, d.won_at, e.data_end_at
