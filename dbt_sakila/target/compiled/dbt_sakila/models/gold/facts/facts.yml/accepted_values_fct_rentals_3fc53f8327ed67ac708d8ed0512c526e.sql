
    
    

with all_values as (

    select
        return_status as value_field,
        count(*) as n_records

    from `analytics`.`fct_rentals`
    group by return_status

)

select *
from all_values
where value_field not in (
    'On time','Late','Not returned'
)


