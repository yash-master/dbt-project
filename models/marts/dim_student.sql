select
    student_id,
    first_name,
    last_name,
    state,
    birth_year
from {{ ref('stg_students') }}
