
    
    

with all_values as (

    select
        demand_level as value_field,
        count(*) as n_records

    from `analytics`.`mart_inventory_efficiency`
    group by demand_level

)

select *
from all_values
where value_field not in (
    'Not stocked','High (5+ per copy)','Normal (2-5 per copy)','Low (2 or fewer per copy)'
)


