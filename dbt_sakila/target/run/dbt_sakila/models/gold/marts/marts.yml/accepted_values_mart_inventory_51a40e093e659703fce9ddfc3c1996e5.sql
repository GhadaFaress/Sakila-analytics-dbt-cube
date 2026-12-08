select
      count(*) as failures,
      case
        when count(*) <> 0 then 'true'
        else 'false'
      end as should_warn,
      case
        when count(*) <> 0 then 'true'
        else 'false'
      end as should_error
    from (
      
    
    

with all_values as (

    select
        stock_status as value_field,
        count(*) as n_records

    from `analytics`.`mart_inventory_efficiency`
    group by stock_status

)

select *
from all_values
where value_field not in (
    'Stocked','Not stocked'
)



      
    ) dbt_internal_test