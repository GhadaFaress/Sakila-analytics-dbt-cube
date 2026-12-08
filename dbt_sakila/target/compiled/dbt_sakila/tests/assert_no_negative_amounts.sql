select payment_id, amount, original_amount
from `analytics`.`fct_payments`
where amount < 0 or original_amount < 0