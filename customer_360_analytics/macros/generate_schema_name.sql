{% macro generate_schema_name(custom_schema_name, node) -%}

    {# If a custom schema is defined, use it exactly as specified #}
    {%- if custom_schema_name is not none -%}
        {{ custom_schema_name | trim }}
        
    {# Fallback to the profile target schema if no custom schema exists #}
    {%- else -%}
        {{ target.schema }}
    {%- endif -%}

{%- endmacro %}

