with source as (
    select * from {{ ref('raw_programs') }}
)

select
    program_id,
    partner_id,
    trim(program_name) as program_name,
    trim(department) as department,
    cast(credit_hours as integer) as credit_hours
from source
