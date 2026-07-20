with source as (
    select * from {{ ref('raw_partners') }}
)

select
    partner_id,
    trim(partner_name) as partner_name,
    lower(trim(partner_tier)) as partner_tier,
    cast(onboarded_date as date) as onboarded_date
from source
