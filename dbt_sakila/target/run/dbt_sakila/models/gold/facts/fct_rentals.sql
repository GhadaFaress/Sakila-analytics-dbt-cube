
  
    

  create  table
    `analytics`.`fct_rentals__dbt_tmp`
    
    
      as
    
    (
      select
    r.rental_id                                             as rental_key,
    cast(date_format(r.rental_date, '%Y%m%d') as unsigned)  as rental_date_key,
    cast(date_format(r.return_date, '%Y%m%d') as unsigned)  as return_date_key,
    hour(r.rental_date)                                     as rental_hour,
    r.customer_id                                           as customer_key,
    r.staff_id                                              as staff_key,
    r.inventory_id                                          as inventory_key,
    coalesce(i.store_id, 0)                                 as store_key,
    coalesce(i.film_id, 0)                                  as film_key,

    f.rental_rate,
    f.rental_duration_days,
    datediff(r.return_date, r.rental_date)                  as days_kept,
    case
        when r.return_date is null then 0
        else greatest(datediff(r.return_date, r.rental_date) - f.rental_duration_days, 0)
    end                                                     as late_days,
    case
        when r.return_date is null then 'Not returned'
        when datediff(r.return_date, r.rental_date) > f.rental_duration_days then 'Late'
        else 'On time'
    end                                                     as return_status
from `analytics`.`silver_rentals` r
left join `analytics`.`silver_inventory` i on i.inventory_id = r.inventory_id
left join `analytics`.`silver_films`     f on f.film_id      = i.film_id
    )

  