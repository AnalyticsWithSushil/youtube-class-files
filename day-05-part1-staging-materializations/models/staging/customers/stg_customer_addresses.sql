with

source as (
    select * from {{ source('quickbite_customers', 'customer_addresses') }}
),

renamed as (
    select
        -- primary key
        address_id,

        -- foreign keys
        customer_id,
        area_id,

        -- attributes
        trim(address_text)                  as address_text,
        coalesce(is_default, false)         as is_default,

        -- source metadata
        _fivetran_synced::timestamp_ntz     as _loaded_at

    from source
)

select
    address_id,
    customer_id,
    area_id,
    address_text,
    is_default,
    _loaded_at,
    {{ add_audit_columns(
        record_source='FIVETRAN',
        src_filename='RAW.QUICKBITE_CUSTOMERS.CUSTOMER_ADDRESSES',
        src_load_dts='_loaded_at',
        hash_columns=['address_id', 'is_default']
    ) }}
from renamed
