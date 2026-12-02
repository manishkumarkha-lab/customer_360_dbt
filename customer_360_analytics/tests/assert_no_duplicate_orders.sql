-- Audits the staging layer to ensure our deduplication worked
select order_id, count(*) as count_records
from {{ ref('stg_orders') }}
group by 1
having count(*) > 1