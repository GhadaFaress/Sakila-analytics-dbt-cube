
  create view `analytics`.`silver_film_categories__dbt_tmp`
    
    
  as (
    select
    fc.film_id,
    c.category_id,
    trim(c.name)  as category_name
from `sakila`.`film_category` fc
join `sakila`.`category` c on c.category_id = fc.category_id
  );