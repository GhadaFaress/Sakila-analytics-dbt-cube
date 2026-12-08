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



      
    ) dbt_internal_test