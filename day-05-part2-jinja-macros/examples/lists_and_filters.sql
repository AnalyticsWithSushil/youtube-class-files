{% set statuses = ['accepted', 'delivered'] %}
{% set column_map = {'order_id': 'order_id', 'tax_amount': 'gst_amount'} %}
{% set full_name = this.schema ~ '.' ~ this.name %}
select
    '{{ statuses | join(", ") }}' as statuses_joined,
    '{{ full_name }}' as full_name,
    '{{ "stg_orders" | upper }}' as upper_name,
    '{{ "stg_orders" | replace("stg_", "") }}' as short_name,
    {{ statuses | length }} as status_count
