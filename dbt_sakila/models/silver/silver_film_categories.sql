select
    fc.film_id,
    c.category_id,
    trim(c.name)  as category_name
from {{ source('sakila', 'film_category') }} fc
join {{ source('sakila', 'category') }} c on c.category_id = fc.category_id