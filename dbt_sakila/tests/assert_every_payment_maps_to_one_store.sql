select payment_id
from {{ ref('fct_payments') }}
group by payment_id
having count(*) <> 1
union all
select payment_id
from {{ ref('fct_payments') }}
where store_key is null