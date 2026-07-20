with source as (
    select * from {{ ref('raw_students') }}
)

select
    student_id,
    trim(first_name) as first_name,
    trim(last_name) as last_name,
    upper(trim(state)) as state,
    cast(birth_year as integer) as birth_year
from source
