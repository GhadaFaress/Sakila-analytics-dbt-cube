select payment_id, amount, original_amount
from {{ ref('fct_payments') }}
where amount < 0 or original_amount < 0