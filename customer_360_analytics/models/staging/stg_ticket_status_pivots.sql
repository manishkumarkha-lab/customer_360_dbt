-- 1. Define the query to get distinct status
{% set get_status_query %}
    select distinct STATUS from {{ source('raw', 'support_ticket_source') }}
{% endset %}

-- 2. Run the query
{% set results = run_query(get_status_query) %}

-- 3. Safely extract the results using the 'execute' flag
{% if execute %}
    {% set status_values = results.columns[0].values() %}
{% else %}
    {% set status_values = [] %}
{% endif %}

-- 4. Build the dynamic pivot table using a Jinja for-loop
select 
    TO_VARCHAR(TRY_TO_DATE(created_date), 'YYYY-MM') as year_month,
    {% for status in status_values %}
    sum(case when status = '{{ status }}' then 1 else 0 end) as {{ status | replace(' ', '_') | lower }}_count
    {% if not loop.last %},{% endif %}
    {% endfor %}
from {{ source('raw', 'support_ticket_source') }}
group by 1

