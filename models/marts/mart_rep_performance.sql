-- Sales-rep view. The source data only records WON deals, so true rep win rate
-- is not computable here; this compares the speed and quality of the deals each rep closed.
select
    sr_id,
    count(*)                                                        as deals_won,
    count(distinct business_segment)                                as segments_covered,
    median(days_to_close)                                           as median_days_to_close,
    round(avg(activated_in_window::int) filter (where has_full_window), 4) as activation_rate_full_window,
    round(avg(gmv_in_window) filter (where has_full_window), 2)     as gmv_per_deal_full_window,
    round(median(declared_monthly_revenue), 2)                      as median_declared_monthly_revenue
from {{ ref('fct_leads') }}
where is_won
group by 1
order by deals_won desc
