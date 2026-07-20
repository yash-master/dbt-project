with source as (
    select * from {{ ref('raw_enrollments') }}
)

select
    enrollment_id,
    {{ sentinel_fk('student_id') }} as student_id,
    {{ sentinel_fk('program_id') }} as program_id,
    {{ sentinel_fk('partner_id') }} as partner_id,
    lower(trim(status)) as status,
    cast(status_date as date) as status_date,
    term
from source
