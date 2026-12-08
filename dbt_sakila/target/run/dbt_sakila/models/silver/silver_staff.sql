
  create view `analytics`.`silver_staff__dbt_tmp`
    
    
  as (
    select
    staff_id,
    store_id,
    address_id,
    concat(trim(first_name), ' ', trim(last_name)) as staff_name,
    lower(trim(email))                       as email,
    (active = 1)                             as is_active
from `sakila`.`staff`
  );