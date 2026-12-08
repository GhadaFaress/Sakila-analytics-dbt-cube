
    
    

with child as (
    select film_id as from_field
    from `sakila`.`film_category`
    where film_id is not null
),

parent as (
    select film_id as to_field
    from `sakila`.`film`
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null


