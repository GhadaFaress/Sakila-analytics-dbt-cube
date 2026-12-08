
  create view `analytics`.`silver_payments__dbt_tmp`
    
    
  as (
    select
    payment_id,
    rental_id,
    customer_id,
    staff_id,
    amount,
    payment_date
from `sakila`.`payment`
  );