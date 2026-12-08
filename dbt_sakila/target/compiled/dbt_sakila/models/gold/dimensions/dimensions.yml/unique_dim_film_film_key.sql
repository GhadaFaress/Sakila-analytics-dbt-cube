
    
    

select
    film_key as unique_field,
    count(*) as n_records

from `analytics`.`dim_film`
where film_key is not null
group by film_key
having count(*) > 1


