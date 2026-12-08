
  
    

  create  table
    `analytics`.`dim_film__dbt_tmp`
    
    
      as
    
    (
      select 0 as film_key, 'Unknown' as title, 'Unknown' as category_name,
       'Unknown' as rating, null as rental_rate,
       null as rental_duration_days, null as length_minutes

union all

select
    f.film_id,
    f.title,
    c.category_name,
    f.rating,
    f.rental_rate,
    f.rental_duration_days,
    f.length_minutes
from `analytics`.`silver_films` f
left join `analytics`.`silver_film_categories` c on c.film_id = f.film_id
    )

  