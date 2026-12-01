select
    mql_id,
    cast(first_contact_date as date)                    as first_contact_date,
    landing_page_id,
    coalesce(nullif(trim(origin), ''), 'unknown')       as lead_source
from {{ source('olist', 'olist_marketing_qualified_leads_dataset') }}
