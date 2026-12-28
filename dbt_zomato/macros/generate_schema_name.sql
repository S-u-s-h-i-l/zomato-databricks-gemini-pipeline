-- Overrides dbt's default schema naming so `+schema: silver` writes directly
-- to `zomato.silver` and `+schema: gold` writes directly to `zomato.gold`
-- (instead of `silver_silver` or `silver_gold`).
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- set default_schema = target.schema -%}
    {%- if custom_schema_name is none -%}
        {{ default_schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
