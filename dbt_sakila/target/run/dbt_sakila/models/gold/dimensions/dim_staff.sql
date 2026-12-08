
  
    

  create  table
    `analytics`.`dim_staff__dbt_tmp`
    
    
      as
    
    (
      select
    staff_id as staff_key,
    staff_name,
    email,
    is_active,
    store_id as home_store_key
from `analytics`.`silver_staff`
    )

  