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
      
    
    

select
    inventory_key as unique_field,
    count(*) as n_records

from `analytics`.`dim_inventory`
where inventory_key is not null
group by inventory_key
having count(*) > 1



      
    ) dbt_internal_test