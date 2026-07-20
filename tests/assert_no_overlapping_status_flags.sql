{#-
    A single enrollment record should never be flagged both "new" and
    "billed" at the same time under this business logic — catches a
    regression in the status-flag macros before it reaches the mart.
    dbt test convention: this query should return zero rows to pass.
-#}

select enrollment_id
from {{ ref('fact_enrollment') }}
where is_new = true and is_billed = true
