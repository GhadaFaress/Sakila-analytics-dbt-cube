select m.store_key, m.revenue_date, m.revenue, p.expected
from {{ ref('mart_daily_revenue_by_store') }} m
join (
    select store_key, date_key, sum(amount) as expected
    from {{ ref('fct_payments') }}
    group by store_key, date_key
) p
  on p.store_key = m.store_key and p.date_key = m.date_key
where abs(m.revenue - p.expected) > 0.001