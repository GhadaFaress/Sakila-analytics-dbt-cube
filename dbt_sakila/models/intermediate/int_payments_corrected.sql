select
    p.payment_id,
    p.rental_id,
    p.customer_id,
    p.staff_id,
    p.payment_date,
    i.store_id,
    i.film_id,
    p.amount as original_amount,
    case
        when r.rental_id is not null
         and r.return_date is null
         and date(r.rental_date) = '{{ var("data_cutoff_date") }}'
            then least(p.amount, f.rental_rate)
        else p.amount
    end as amount
from {{ ref('silver_payments') }} p
left join {{ ref('silver_rentals') }}   r on r.rental_id    = p.rental_id
left join {{ ref('silver_inventory') }} i on i.inventory_id = r.inventory_id
left join {{ ref('silver_films') }}     f on f.film_id      = i.film_id