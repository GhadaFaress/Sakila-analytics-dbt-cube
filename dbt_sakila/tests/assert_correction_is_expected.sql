select 'correction affects only unreturned cutoff rentals' as check_name
from {{ ref('fct_payments') }} p
join {{ ref('silver_rentals') }} r on r.rental_id = p.rental_id
where p.amount <> p.original_amount
  and (r.return_date is not null
       or date(r.rental_date) <> '{{ var("data_cutoff_date") }}')