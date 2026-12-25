-- Grain: one row per payment method the business offers, used or not.
-- Built from the master list (stg_payment_methods), not from payment events: a dimension built from events
-- misses methods nobody has used yet (EMI was missing in the old version).
-- Key is the hash of the method NAME, because stg_payments.payment_method carries the name, not the ID.
-- If the payments source starts sending IDs, change the key.
select
    {{ generate_surrogate_key(['payment_method_name']) }}  as payment_method_key,
    payment_method_name                                     as payment_method,
    payment_method_id,
    case payment_method_name
        when 'upi'              then 'UPI (Unified Payments Interface)'
        when 'credit_card'      then 'Credit Card'
        when 'debit_card'       then 'Debit Card'
        when 'net_banking'      then 'Net Banking'
        when 'wallet'           then 'Digital Wallet'
        when 'phonepe'          then 'PhonePe'
        when 'amazon_pay'       then 'Amazon Pay'
        when 'cash_on_delivery' then 'Cash on Delivery'
        when 'emi'              then 'EMI (No Cost / Low Cost)'
        when 'pay_later'        then 'Buy Now Pay Later'
        else payment_method_name
    end                                                     as payment_method_label,
    payment_method_group,
    gateway_fee_rate
from {{ ref('stg_payment_methods') }}
