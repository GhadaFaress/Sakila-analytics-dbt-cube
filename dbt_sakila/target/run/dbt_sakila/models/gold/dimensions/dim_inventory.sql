
  
    

  create  table
    `analytics`.`dim_inventory__dbt_tmp`
    
    
      as
    
    (
      select
    inventory_id as inventory_key,
    film_id      as film_key,
    store_id     as store_key
from `analytics`.`silver_inventory`
    )

  