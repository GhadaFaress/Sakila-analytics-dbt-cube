select 'rental count' as check_name
where (select count(*) from {{ ref('fct_rentals') }})
   <> (select count(*) from {{ source('sakila', 'rental') }})

union all

select 'payment count'
where (select count(*) from {{ ref('fct_payments') }})
   <> (select count(*) from {{ source('sakila', 'payment') }})

union all

select 'original revenue'
where abs((select sum(original_amount) from {{ ref('fct_payments') }})
        - (select sum(amount) from {{ source('sakila', 'payment') }})) > 0.001

union all

select 'customer mart revenue'
where abs((select sum(revenue) from {{ ref('mart_customer_loyalty') }})
        - (select sum(amount) from {{ ref('fct_payments') }})) > 0.001