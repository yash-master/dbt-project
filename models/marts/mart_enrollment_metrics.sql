{#-
    The semantic layer: one governed definition per metric, per partner/term,
    so partner-facing reporting stops re-deriving "what counts as active"
    independently in every dashboard.
-#}

with fct as (
    select * from {{ ref('fact_enrollment') }}
),

partners as (
    select * from {{ ref('dim_partner') }}
)

select
    p.partner_id,
    p.partner_name,
    f.term,
    count(*) as total_enrollments,
    sum(case when f.is_new then 1 else 0 end) as new_enrollments,
    sum(case when f.is_melted then 1 else 0 end) as melted_enrollments,
    sum(case when f.is_billed then 1 else 0 end) as billed_enrollments,
    sum(case when f.is_month_end_active then 1 else 0 end) as month_end_active_enrollments
from fct f
left join partners p on f.partner_id = p.partner_id
group by 1, 2, 3
