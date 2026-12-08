
  create view `analytics`.`silver_addresses__dbt_tmp`
    
    
  as (
    select
    a.address_id,
    trim(a.address)       as address,
    trim(a.district)      as district,
    a.postal_code,
    ci.city_id,
    trim(ci.city)         as city,
    co.country_id,
    trim(co.country)      as country
from `sakila`.`address` a
join `sakila`.`city`    ci on ci.city_id    = a.city_id
join `sakila`.`country` co on co.country_id = ci.country_id
  );