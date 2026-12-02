{% snapshot snp_customers %}

{{
    config(
        target_database='CUSTOMER360',     
        target_schema='snapshots',     
        unique_key='customer_id', 
        strategy='check',         
        check_cols=['contract_tier', 'account_owner', 'segment', 'active_flag'],
        invalidate_hard_deletes=True 
    )
}}

select * 
from {{ source('raw', 'cust_source') }}

{% endsnapshot %}

