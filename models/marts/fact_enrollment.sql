with enrollments as (
    select * from {{ ref('int_enrollment_status_flags') }}
)

select
    {{ dbt_utils.generate_surrogate_key(['enrollment_id']) }} as enrollment_key,
    enrollment_id,
    student_id,
    program_id,
    partner_id,
    status,
    status_date,
    term,
    is_new,
    is_melted,
    is_billed,
    is_month_end_active,
    current_timestamp as dbt_loaded_at
from enrollments
