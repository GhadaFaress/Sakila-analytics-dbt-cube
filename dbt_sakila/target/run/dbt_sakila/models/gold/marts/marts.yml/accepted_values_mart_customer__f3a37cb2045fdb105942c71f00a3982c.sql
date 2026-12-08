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
        segment as value_field,
        count(*) as n_records

    from `analytics`.`mart_customer_loyalty`
    group by segment

)

select *
from all_values
where value_field not in (
    'Heavy (35+)','Regular (25-34)','Light (under 25)'
)



      
    ) dbt_internal_test