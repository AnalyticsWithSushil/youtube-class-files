{% macro assert_column_exists(relation, column_name) %}
    {% if execute %}
        {% set cols = adapter.get_columns_in_relation(relation) | map(attribute='name') | map('lower') | list %}
        {% if column_name | lower not in cols %}
            {{ exceptions.raise_compiler_error("Column " ~ column_name ~ " not found in " ~ relation ~ ". Found: " ~ cols | join(', ')) }}
        {% endif %}
    {% endif %}
{% endmacro %}
