
    
    

with child as (
    select film_key as from_field
    from `analytics`.`dim_inventory`
    where film_key is not null
),

parent as (
    select film_key as to_field
    from `analytics`.`dim_film`
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null


