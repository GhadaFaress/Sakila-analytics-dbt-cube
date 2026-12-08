
    
    

with child as (
    select inventory_key as from_field
    from `analytics`.`fct_rentals`
    where inventory_key is not null
),

parent as (
    select inventory_key as to_field
    from `analytics`.`dim_inventory`
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null


