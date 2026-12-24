with

source as (
    select * from {{ source('quickbite_geography', 'areas') }}
),

renamed as (
    select
        -- primary key
        area_id,

        -- foreign keys
        city_id,

        -- attributes
        trim(area_name)                     as area_name,
        trim(pin_code)                      as pin_code,

        -- source metadata
        _fivetran_synced::timestamp_ntz     as _loaded_at

    from source
)

select
    area_id,
    city_id,
    area_name,
    pin_code,
    _loaded_at,
    {{ add_audit_columns(
        record_source='FIVETRAN',
        src_filename='RAW.QUICKBITE_GEOGRAPHY.AREAS',
        src_load_dts='_loaded_at',
        hash_columns=['area_id', 'area_name']
    ) }}
from renamed
