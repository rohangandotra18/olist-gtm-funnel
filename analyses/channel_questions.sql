-- Questions the memo should answer. Run with: dbt compile, then paste into duckdb,
-- or open warehouse.duckdb in DuckDB / Hex / any SQL client.

-- 1. Which lead sources produce revenue, not just deals?
select lead_source, mqls, win_rate, activation_rate, gmv_per_deal_full_window,
       round(gmv_full_window / nullif(mqls, 0), 2) as gmv_per_mql_proxy
from {{ ref('mart_funnel_by_source') }}
order by gmv_per_mql_proxy desc nulls last;

-- 2. Do landing pages matter within a source?
select lead_source, landing_page_id, count(*) as mqls, round(avg(is_won::int), 4) as win_rate
from {{ ref('fct_leads') }}
group by 1, 2
having count(*) >= 50
order by win_rate desc;

-- 3. Does declared revenue at close predict actual GMV? (sales-qualification signal)
select business_segment,
       count(*) as deals,
       corr(declared_monthly_revenue, gmv_in_window) as corr_declared_vs_actual
from {{ ref('fct_leads') }}
where is_won and has_full_window
group by 1
having count(*) >= 20
order by deals desc;
