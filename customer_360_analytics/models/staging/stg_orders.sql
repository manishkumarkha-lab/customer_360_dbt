{{
    config(
        materialized='incremental',
        unique_key='order_id'
    )
}}

with source as (
    select * from {{ source('raw', 'orders_source') }}
    
    {% if is_incremental() %}
        
        -- 1. If Airflow passes a specific date (Backfill / Scheduled Run)
        {% if var('execution_date', none) is not none %}
            
            -- Cast the Airflow string (YYYY-MM-DD) to a date and filter
            where try_cast(order_date as date) >= cast('{{ var("execution_date") }}' as date)
              -- Optional: Bound the upper limit so a backfill only processes one day of data
              and try_cast(order_date as date) < dateadd(day, 1, cast('{{ var("execution_date") }}' as date))
              
        -- 2. Fallback for manual local runs without variables
        {% else %}
            where try_cast(order_date as date) >= (select dateadd(day, -3, max(order_date)) from {{ this }})
        {% endif %}
        
    {% endif %}
),

deduped as (
    select 
        *,
        row_number() over (
            partition by order_id 
            order by try_cast(order_date as date) desc -- Keep the most recently updated record in this batch
        ) as row_num
    from source
),

staged as (
    select
        -- IDs
        cast(order_id as varchar) as order_id,
        cast(customer_id as varchar) as customer_id,
        
        -- Dates
        try_cast(order_date as date) as order_date,
        
        -- Financials (Safe casting)
        try_cast(order_amount as number(38, 2)) as order_amount,
        try_cast(discount_pct as number(5, 4)) as discount_pct,
        upper(trim(currency)) as currency,
        
        -- Metrics
        try_cast(quantity as integer) as quantity,
        
        -- Dimensions (USING OUR NEW MACRO)
        {{ clean_string('product_category') }} as product_category,
        {{ clean_string('sales_channel') }} as sales_channel,
        {{ clean_string('payment_status') }} as payment_status,
        {{ clean_string('delivery_status') }} as delivery_status,
        trim(sales_rep) as sales_rep,
        {{ clean_string('source_system') }} as source_system

    from deduped
    where row_num = 1 
      and order_id is not null
)

select * from staged WHERE TRY_CAST(order_date AS DATE) IS NOT NULL