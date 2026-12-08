select 'correction affects only unreturned cutoff rentals' as check_name
from `analytics`.`fct_payments` p
join `analytics`.`silver_rentals` r on r.rental_id = p.rental_id
where p.amount <> p.original_amount
  and (r.return_date is not null
       or date(r.rental_date) <> '2006-02-14')