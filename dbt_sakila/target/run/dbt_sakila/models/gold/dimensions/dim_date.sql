
  
    

  create  table
    `analytics`.`dim_date__dbt_tmp`
    
    
      as
    
    (
      with recursive bounds as (
    select
        date(least(
            (select min(rental_date)  from `analytics`.`silver_rentals`),
            (select min(payment_date) from `analytics`.`silver_payments`)
        )) as start_date,
        date(greatest(
            (select max(rental_date)  from `analytics`.`silver_rentals`),
            (select max(return_date)  from `analytics`.`silver_rentals`),
            (select max(payment_date) from `analytics`.`silver_payments`)
        )) as end_date
),

days as (
    select start_date as date_day, end_date from bounds
    union all
    select date_add(date_day, interval 1 day), end_date
    from days
    where date_day < end_date
),

activity as (
    select distinct date(rental_date) as date_day
    from `analytics`.`silver_rentals`
)

select
    cast(date_format(d.date_day, '%Y%m%d') as unsigned) as date_key,
    d.date_day                                          as full_date,
    year(d.date_day)                                    as year_number,
    month(d.date_day)                                   as month_number,
    monthname(d.date_day)                               as month_name,
    date_format(d.date_day, '%Y-%m')                    as month_label,
    weekday(d.date_day) + 1                             as weekday_number,
    dayname(d.date_day)                                 as weekday_name,
    weekday(d.date_day) >= 5                            as is_weekend,
    a.date_day is not null                              as has_rentals
from days d
left join activity a on a.date_day = d.date_day
    )

  