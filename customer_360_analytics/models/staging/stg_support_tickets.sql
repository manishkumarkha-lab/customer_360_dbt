with source as (
    select * from {{ source('raw', 'support_ticket_source') }}
),

staged as (
    select
        -- IDs
        cast(ticket_id as varchar) as ticket_id,
        cast(customer_id as varchar) as customer_id,
        
        -- Dates & Timestamps
        try_cast(created_date as timestamp) as created_at,
        cast(resolved_date as timestamp) as resolved_at,
        
        -- Ticket Attributes
        {{ clean_string('severity') }} as severity,
        {{ clean_string('status') }} as status,
        {{ clean_string('ticket_type') }} as ticket_type,
        {{ clean_string('product_area') }} as product_area,
        trim(assigned_team) as assigned_team,
        
        -- Metrics
        try_cast(satisfaction_score as integer) as satisfaction_score,
        cast(reopened_flag as boolean) as is_reopened,
        try_cast(sla_hours as integer) as sla_hours

    from source
)

select * from staged