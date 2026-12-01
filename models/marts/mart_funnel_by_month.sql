-- Monthly MQL cohorts. Recent cohorts have had less time to close, so their
-- win rate is a floor, not a final number (right-censoring).
select
    contact_month,
    count(*)                                                        as mqls,
    count(*) filter (where is_won)                                  as deals_won,
    round(avg(is_won::int), 4)                                      as win_rate,
    count(*) filter (where is_won and days_to_close <= 30)          as won_within_30d,
    round(avg((is_won and days_to_close <= 30)::int), 4)            as win_rate_30d
from {{ ref('fct_leads') }}
group by 1
order by 1
