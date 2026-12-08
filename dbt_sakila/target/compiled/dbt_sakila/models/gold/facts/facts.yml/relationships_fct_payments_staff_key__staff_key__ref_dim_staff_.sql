
    
    

with child as (
    select staff_key as from_field
    from `analytics`.`fct_payments`
    where staff_key is not null
),

parent as (
    select staff_key as to_field
    from `analytics`.`dim_staff`
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null


