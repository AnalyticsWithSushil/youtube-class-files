select
    customer_id,
    {% if target.name == 'prod' -%}
    customer_email
    {%- else -%}
    md5(lower(trim(customer_email)))
    {%- endif %} as customer_email
from {{ source('quickbite_customers', 'customers') }}
