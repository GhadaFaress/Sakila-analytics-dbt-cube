
    
    

select
    inventory_key as unique_field,
    count(*) as n_records

from `analytics`.`dim_inventory`
where inventory_key is not null
group by inventory_key
having count(*) > 1


