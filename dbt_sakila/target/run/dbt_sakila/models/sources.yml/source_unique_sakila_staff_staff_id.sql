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
    staff_id as unique_field,
    count(*) as n_records

from `sakila`.`staff`
where staff_id is not null
group by staff_id
having count(*) > 1



      
    ) dbt_internal_test