with

source as (
    select * from {{ source('quickbite_payments', 'payment_methods') }}
),

renamed as (
    select
        -- primary key
        payment_method_id,

        -- attributes
        lower(trim(payment_method_name))    as payment_method_name,
        lower(trim(payment_method_group))   as payment_method_group,

        -- float in RAW: fixed scale so 0.006 stays 0.0060
        gateway_fee_rate::number(6, 4)      as gateway_fee_rate

    from source
)

select
    payment_method_id,
    payment_method_name,
    payment_method_group,
    gateway_fee_rate,
    {{ add_audit_columns(
        record_source='MANUAL_LOOKUP',
        src_filename='RAW.QUICKBITE_PAYMENTS.PAYMENT_METHODS',
        hash_columns=['payment_method_id', 'gateway_fee_rate']
    ) }}
from renamed
