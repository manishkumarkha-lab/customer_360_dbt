with customers as (
    select * from {{ ref('stg_customers') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
),

tickets as (
    select * from {{ ref('stg_support_tickets') }}
),

-- Aggregate Order Metrics
order_metrics as (
    select
        customer_id,
        count(distinct order_id) as total_orders,
        sum(order_amount) as total_revenue,
        max(order_date) as last_order_date
    from orders
    group by 1
),

-- Aggregate Ticket Metrics
ticket_metrics as (
    select
        customer_id,
        count(distinct ticket_id) as total_tickets,
        count(case when status != 'closed' and status != 'resolved' then ticket_id end) as open_tickets,
        
        -- Calculate avg resolution time in hours using Snowflake's datediff
        avg(
            case 
                when resolved_at is not null 
                then datediff('hour', created_at, resolved_at) 
            end
        ) as avg_resolution_time_hrs,
        
        avg(satisfaction_score) as avg_satisfaction_score
    from tickets
    group by 1
),

-- Final Join and Business Logic Calculation
final as (
    select
        c.customer_id,
        c.customer_name,
        c.signup_date,
        c.region,
        c.segment,
        c.industry,
        c.is_active,
        
        -- Coalesce metrics to handle customers with no orders/tickets
        coalesce(o.total_orders, 0) as lifetime_orders,
        coalesce(o.total_revenue, 0.00) as lifetime_revenue,
        o.last_order_date,
        
        coalesce(t.total_tickets, 0) as lifetime_tickets,
        coalesce(t.open_tickets, 0) as current_open_tickets,
        t.avg_resolution_time_hrs,
        t.avg_satisfaction_score,
        
        -- Business Logic: Value Tier
        case
            when coalesce(o.total_revenue, 0) >= 50000 then 'Platinum'
            when coalesce(o.total_revenue, 0) >= 10000 then 'Gold'
            when coalesce(o.total_revenue, 0) > 0 then 'Silver'
            else 'Churn Risk / Zero Value'
        end as value_tier,
        
        -- Business Logic: Customer Risk Flag
        case
            when c.is_active = false then true
            when coalesce(t.open_tickets, 0) > 3 then true
            when t.avg_satisfaction_score < 2.5 then true
            when coalesce(o.total_orders, 0) > 0 
                 and datediff('day', o.last_order_date, current_date()) > 180 then true
            else false
        end as is_at_risk

    from customers c
    left join order_metrics o on c.customer_id = o.customer_id
    left join ticket_metrics t on c.customer_id = t.customer_id
)

select * from final