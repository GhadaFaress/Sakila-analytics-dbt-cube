
  
    

  create  table
    `analytics`.`dim_store__dbt_tmp`
    
    
      as
    
    (
      select 0 as store_key, 'Unknown' as store_name, 'Unknown' as city,
       'Unknown' as country, 'Unknown' as manager_name

union all

select
    s.store_id,
    concat('Store ', s.store_id, ' - ', a.city, ' (', a.country, ')'),
    a.city,
    a.country,
    m.staff_name
from `analytics`.`silver_stores` s
join `analytics`.`silver_addresses` a on a.address_id = s.address_id
join `analytics`.`silver_staff` m     on m.staff_id   = s.manager_staff_id
    )

  