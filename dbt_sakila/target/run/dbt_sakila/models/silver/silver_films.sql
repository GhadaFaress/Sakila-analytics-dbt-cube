
  create view `analytics`.`silver_films__dbt_tmp`
    
    
  as (
    select
    film_id,
    trim(title)                              as title,
    rating,
    release_year,
    cast(length as signed)                   as length_minutes,
    cast(rental_rate as decimal(5,2))        as rental_rate,
    cast(rental_duration as signed)          as rental_duration_days,
    cast(replacement_cost as decimal(5,2))   as replacement_cost
from `sakila`.`film`
  );