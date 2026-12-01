select
    mql_id,
    seller_id,
    sdr_id,
    sr_id,
    cast(won_date as timestamp)                         as won_at,
    cast(won_date as date)                              as won_date,
    coalesce(business_segment, 'unknown')               as business_segment,
    coalesce(lead_type, 'unknown')                      as lead_type,
    coalesce(lead_behaviour_profile, 'unknown')         as lead_behaviour_profile,
    business_type,
    has_company,
    has_gtin,
    average_stock,
    declared_product_catalog_size,
    cast(declared_monthly_revenue as double)            as declared_monthly_revenue
from {{ source('olist', 'olist_closed_deals_dataset') }}
