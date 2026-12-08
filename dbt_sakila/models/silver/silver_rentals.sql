select
    rental_id,
    inventory_id,
    customer_id,
    staff_id,
    rental_date,
    return_date
from {{ source('sakila', 'rental') }}