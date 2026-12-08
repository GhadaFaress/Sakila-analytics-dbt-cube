
  create view `analytics`.`silver_inventory__dbt_tmp`
    
    
  as (
    select
    inventory_id,
    film_id,
    store_id,
    last_update
from `sakila`.`inventory`
  );