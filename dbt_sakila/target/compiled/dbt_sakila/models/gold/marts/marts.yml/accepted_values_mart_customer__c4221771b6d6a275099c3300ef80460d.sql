
    
    

with all_values as (

    select
        revenue_group as value_field,
        count(*) as n_records

    from `analytics`.`mart_customer_loyalty`
    group by revenue_group

)

select *
from all_values
where value_field not in (
    'Top 20%','Other 80%'
)


