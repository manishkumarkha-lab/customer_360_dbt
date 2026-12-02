-- Identifies tickets that are open but mistakenly have a resolution date
select ticket_id, status, resolved_at
from {{ ref('stg_support_tickets') }}
where status not in ('closed', 'resolved')
  and resolved_at is not null