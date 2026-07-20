{#-
    Centralizes enrollment status business logic in one place so "what
    counts as active/melted/billed" is defined exactly once, instead of
    being re-derived differently in every downstream report.
-#}

with enrollments as (
    select * from {{ ref('stg_enrollments') }}
)

select
    enrollment_id,
    student_id,
    program_id,
    partner_id,
    status,
    status_date,
    term,
    {{ is_new_enrollment('status') }} as is_new,
    {{ is_melted_enrollment('status') }} as is_melted,
    {{ is_billed_enrollment('status') }} as is_billed,
    {{ is_month_end_active('status') }} as is_month_end_active
from enrollments
