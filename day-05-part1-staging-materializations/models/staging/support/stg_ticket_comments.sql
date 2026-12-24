with

source as (
    select * from {{ source('quickbite_support', 'ticket_comments') }}
),

renamed as (
    select
        -- primary key
        comment_id,

        -- foreign keys
        ticket_id,

        -- attributes
        lower(trim(commenter_type))             as commenter_type,
        comment_text,

        -- timestamps (UTC)
        commented_at::timestamp_ntz             as commented_at,

        -- source metadata
        _airbyte_extracted_at::timestamp_ntz    as _loaded_at

    from source
)

select
    comment_id,
    ticket_id,
    commenter_type,
    comment_text,
    commented_at,
    _loaded_at,
    {{ add_audit_columns(
        record_source='AIRBYTE',
        src_filename='RAW.QUICKBITE_SUPPORT.TICKET_COMMENTS',
        src_load_dts='_loaded_at',
        hash_columns=['comment_id', 'commented_at']
    ) }}
from renamed
