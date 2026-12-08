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
      select payment_id, amount, original_amount
from `analytics`.`fct_payments`
where amount < 0 or original_amount < 0
      
    ) dbt_internal_test