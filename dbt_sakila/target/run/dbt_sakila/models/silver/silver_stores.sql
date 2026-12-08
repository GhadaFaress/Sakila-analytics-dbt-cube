
  create view `analytics`.`silver_stores__dbt_tmp`
    
    
  as (
    select
    store_id,
    manager_staff_id,
    address_id,
    last_update
from `sakila`.`store`
  );