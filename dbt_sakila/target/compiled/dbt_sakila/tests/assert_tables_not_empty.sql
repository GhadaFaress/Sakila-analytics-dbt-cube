select 'fct_rentals' as table_name where (select count(*) from `analytics`.`fct_rentals`) = 0
union all
select 'fct_payments' where (select count(*) from `analytics`.`fct_payments`) = 0
union all
select 'mart_customer_loyalty' where (select count(*) from `analytics`.`mart_customer_loyalty`) = 0
union all
select 'mart_inventory_efficiency' where (select count(*) from `analytics`.`mart_inventory_efficiency`) = 0