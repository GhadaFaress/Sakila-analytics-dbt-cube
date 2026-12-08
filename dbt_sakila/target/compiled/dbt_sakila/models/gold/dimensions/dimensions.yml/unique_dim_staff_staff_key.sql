
    
    

select
    staff_key as unique_field,
    count(*) as n_records

from `analytics`.`dim_staff`
where staff_key is not null
group by staff_key
having count(*) > 1


