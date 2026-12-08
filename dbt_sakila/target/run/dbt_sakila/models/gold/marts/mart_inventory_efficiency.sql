
  
    

  create  table
    `analytics`.`mart_inventory_efficiency__dbt_tmp`
    
    
      as
    
    (
      with copy_usage as (
    select
        i.film_key,
        i.store_key,
        count(*)                              as copies,
        sum(coalesce(r.rentals, 0) = 0)       as copies_never_rented
    from `analytics`.`dim_inventory` i
    left join (
        select inventory_key, count(*) as rentals
        from `analytics`.`fct_rentals`
        group by inventory_key
    ) r on r.inventory_key = i.inventory_key
    group by i.film_key, i.store_key
),

film_rentals as (
    select film_key, store_key, count(*) as rentals
    from `analytics`.`fct_rentals`
    group by film_key, store_key
),

film_revenue as (
    select film_key, store_key, sum(amount) as revenue
    from `analytics`.`fct_payments`
    group by film_key, store_key
),

base as (
    select
        s.store_key,
        s.store_name,
        f.film_key,
        f.title,
        f.category_name,
        coalesce(c.copies, 0)               as copies,
        coalesce(c.copies_never_rented, 0)  as copies_never_rented,
        coalesce(r.rentals, 0)              as rentals,
        coalesce(v.revenue, 0)              as revenue
    from `analytics`.`dim_film` f
    cross join `analytics`.`dim_store` s
    left join copy_usage    c on c.film_key = f.film_key and c.store_key = s.store_key
    left join film_rentals  r on r.film_key = f.film_key and r.store_key = s.store_key
    left join film_revenue  v on v.film_key = f.film_key and v.store_key = s.store_key
    where f.film_key <> 0
      and s.store_key <> 0
)

select
    store_key,
    store_name,
    film_key,
    title,
    category_name,
    copies,
    copies_never_rented,
    rentals,
    revenue,
    case when copies = 0 then 'Not stocked' else 'Stocked' end as stock_status,
    round(rentals / nullif(copies, 0), 1)                      as rentals_per_copy,
    case
        when copies = 0                  then 'Not stocked'
        when rentals / copies >= 5       then 'High (5+ per copy)'
        when rentals / copies <= 2       then 'Low (2 or fewer per copy)'
        else 'Normal (2-5 per copy)'
    end                                                        as demand_level
from base
    )

  