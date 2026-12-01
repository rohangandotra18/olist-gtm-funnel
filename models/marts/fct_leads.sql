-- One row per MQL: the grain everything else rolls up from.
select
    m.mql_id,
    m.lead_source,
    m.landing_page_id,
    m.first_contact_date,
    date_trunc('month', m.first_contact_date)            as contact_month,
    d.mql_id is not null                                  as is_won,
    d.won_date,
    date_diff('day', m.first_contact_date, d.won_date)    as days_to_close,
    d.sdr_id,
    d.sr_id,
    d.seller_id,
    d.business_segment,
    d.lead_type,
    d.lead_behaviour_profile,
    d.business_type,
    d.declared_monthly_revenue,
    r.first_sale_at is not null                           as has_first_sale,
    r.first_sale_at,
    r.activated_in_window,
    r.orders_in_window,
    r.gmv_in_window,
    r.days_observed,
    r.has_full_window
from {{ ref('stg_mqls') }} m
left join {{ ref('stg_closed_deals') }} d using (mql_id)
left join {{ ref('int_seller_revenue') }} r using (mql_id)
