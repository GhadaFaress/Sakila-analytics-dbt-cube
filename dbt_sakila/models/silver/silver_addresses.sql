select
    a.address_id,
    trim(a.address)       as address,
    trim(a.district)      as district,
    a.postal_code,
    ci.city_id,
    trim(ci.city)         as city,
    co.country_id,
    trim(co.country)      as country
from {{ source('sakila', 'address') }} a
join {{ source('sakila', 'city') }}    ci on ci.city_id    = a.city_id
join {{ source('sakila', 'country') }} co on co.country_id = ci.country_id