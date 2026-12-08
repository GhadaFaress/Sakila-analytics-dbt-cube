
  
    

  create  table
    `analytics`.`fct_payments__dbt_tmp`
    
    
      as
    
    (
      select
    payment_id,
    rental_id,
    cast(date_format(payment_date, '%Y%m%d') as unsigned)   as date_key,
    customer_id                                             as customer_key,
    staff_id                                                as staff_key,
    coalesce(store_id, 0)                                   as store_key,
    coalesce(film_id, 0)                                    as film_key,
    amount,
    original_amount
from `analytics`.`int_payments_corrected`
    )

  