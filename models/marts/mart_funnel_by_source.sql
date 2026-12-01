-- Channel scorecard: MQL -> Won -> First sale -> Revenue, per lead source.
select
    lead_source,
    count(*)                                                        as mqls,
    count(*) filter (where is_won)                                  as deals_won,
    round(avg(is_won::int), 4)                                      as win_rate,
    median(days_to_close)                                           as median_days_to_close,
    -- Activation and revenue only over deals with a full observation window
    -- (see int_seller_revenue); later deals haven't had time to sell yet.
    count(*) filter (where has_full_window)                         as deals_full_window,
    round(avg(activated_in_window::int) filter (where has_full_window), 4)
                                                                    as activation_rate_full_window,
    round(sum(gmv_in_window) filter (where has_full_window), 2)     as gmv_full_window,
    round(avg(gmv_in_window) filter (where has_full_window), 2)     as gmv_per_deal_full_window,
    -- GMV is extremely skewed (median deal = 0), so report the median and the top seller's share too.
    round(median(gmv_in_window) filter (where has_full_window), 2)  as median_gmv_full_window,
    round(max(gmv_in_window) filter (where has_full_window)
          / nullif(sum(gmv_in_window) filter (where has_full_window), 0), 4)
                                                                    as top_seller_share_of_gmv
from {{ ref('fct_leads') }}
group by 1
order by mqls desc
