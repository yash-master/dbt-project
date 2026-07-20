select
    partner_id,
    partner_name,
    partner_tier,
    onboarded_date
from {{ ref('stg_partners') }}
