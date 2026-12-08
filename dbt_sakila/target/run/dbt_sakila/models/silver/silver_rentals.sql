
  create view `analytics`.`silver_rentals__dbt_tmp`
    
    
  as (
    select
    rental_id,
    inventory_id,
    customer_id,
    staff_id,
    rental_date,
    return_date
from `sakila`.`rental`
  );