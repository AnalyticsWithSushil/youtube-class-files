with

source as (
    select * from {{ source('quickbite_engagement', 'reviews') }}
),

renamed as (
    select
        -- primary key
        review_id,

        -- foreign keys
        rating_id,

        -- attributes
        review_text,
        lower(trim(sentiment_label))            as sentiment_label,

        -- timestamps (UTC)
        submitted_at::timestamp_ntz             as submitted_at,

        -- source metadata
        _airbyte_extracted_at::timestamp_ntz    as _loaded_at

    from source
)

select
    review_id,
    rating_id,
    review_text,
    sentiment_label,
    submitted_at,
    _loaded_at,
    {{ add_audit_columns(
        record_source='AIRBYTE',
        src_filename='RAW.QUICKBITE_ENGAGEMENT.REVIEWS',
        src_load_dts='_loaded_at',
        hash_columns=['review_id', 'sentiment_label']
    ) }}
from renamed
