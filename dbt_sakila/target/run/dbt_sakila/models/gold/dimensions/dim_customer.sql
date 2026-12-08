
  
    

  create  table
    `analytics`.`dim_customer__dbt_tmp`
    
    
      as
    
    (
      select
    c.customer_id as customer_key,
    c.customer_name,
    c.email,
    c.is_active,
    c.store_id    as home_store_key,
    a.city,
    a.country
from `analytics`.`silver_customers` c
join `analytics`.`silver_addresses` a on a.address_id = c.address_id
    )

  