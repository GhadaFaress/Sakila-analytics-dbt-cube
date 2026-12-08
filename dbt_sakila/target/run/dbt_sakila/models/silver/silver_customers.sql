
  create view `analytics`.`silver_customers__dbt_tmp`
    
    
  as (
    select
    customer_id,
    store_id,
    address_id,
    trim(first_name)                         as first_name,
    trim(last_name)                          as last_name,
    concat(trim(first_name), ' ', trim(last_name)) as customer_name,
    lower(trim(email))                       as email,
    (active = 1)                             as is_active,
    create_date
from `sakila`.`customer`
  );