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
      select 'rental count' as check_name
where (select count(*) from `analytics`.`fct_rentals`)
   <> (select count(*) from `sakila`.`rental`)

union all

select 'payment count'
where (select count(*) from `analytics`.`fct_payments`)
   <> (select count(*) from `sakila`.`payment`)

union all

select 'original revenue'
where abs((select sum(original_amount) from `analytics`.`fct_payments`)
        - (select sum(amount) from `sakila`.`payment`)) > 0.001

union all

select 'customer mart revenue'
where abs((select sum(revenue) from `analytics`.`mart_customer_loyalty`)
        - (select sum(amount) from `analytics`.`fct_payments`)) > 0.001
      
    ) dbt_internal_test