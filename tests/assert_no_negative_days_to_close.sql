{{ config(severity = 'warn') }}
-- A deal closing before first contact means a data-entry problem worth reporting in the memo.
select mql_id, first_contact_date, won_date, days_to_close
from {{ ref('fct_leads') }}
where days_to_close < 0
