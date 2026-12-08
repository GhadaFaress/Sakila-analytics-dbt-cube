
  
    

  create  table
    `analytics`.`mart_customer_loyalty__dbt_tmp`
    
    
      as
    
    (
      with rentals as (
    select
        customer_key,
        count(*)                                  as rentals,
        sum(return_status <> 'Not returned')      as returned_rentals,
        sum(return_status = 'Late')               as late_returns
    from `analytics`.`fct_rentals`
    group by customer_key
),

payments as (
    select customer_key, sum(amount) as revenue
    from `analytics`.`fct_payments`
    group by customer_key
),

customers as (
    select
        c.customer_key,
        c.customer_name,
        c.email,
        case when c.is_active then 'Active' else 'Inactive' end as status,
        coalesce(r.rentals, 0)                     as rentals,
        coalesce(p.revenue, 0)                     as revenue,
        coalesce(r.late_returns, 0)                as late_returns,
        r.returned_rentals
    from `analytics`.`dim_customer` c
    left join rentals  r on r.customer_key = c.customer_key
    left join payments p on p.customer_key = c.customer_key
)

select
    customer_key,
    customer_name,
    email,
    status,
    rentals,
    revenue,
    case
        when rentals >= 35 then 'Heavy (35+)'
        when rentals >= 25 then 'Regular (25-34)'
        else 'Light (under 25)'
    end                                            as segment,
    floor(rentals / 5) * 5                         as rentals_band,
    case
        when percent_rank() over (order by revenue desc) < 0.2 then 'Top 20%'
        else 'Other 80%'
    end                                            as revenue_group,
    late_returns,
    round(late_returns / nullif(returned_rentals, 0), 3) as late_rate
from customers
    )

  