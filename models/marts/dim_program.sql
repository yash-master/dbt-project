select
    program_id,
    partner_id,
    program_name,
    department,
    credit_hours
from {{ ref('stg_programs') }}
