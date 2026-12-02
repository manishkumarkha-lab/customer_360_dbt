with source as (
    select * from {{ source('raw', 'cust_source') }}
),

staged as (
    select
        -- IDs
        cast(customer_id as varchar) as customer_id,
        
        -- Strings: Clean and standardize casing
        trim(initcap(customer_name)) as customer_name,
        {{ clean_string('region') }} as region,
        {{ clean_string('segment') }} as segment,
        {{ clean_string('industry') }} as industry,
        trim(account_owner) as account_owner,
        upper(trim(contract_tier)) as contract_tier,
        upper(trim(country)) as country,
        
        -- Dates & Numerics
        try_cast(signup_date as date) as signup_date,
        cast(employee_count as integer) as employee_count,
        
        -- Booleans
        cast(active_flag as boolean) as is_active

    from source
)

select * from staged