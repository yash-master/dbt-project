# Enrollment Lakehouse — dbt Project (Local, DuckDB)

A dimensional dbt project modeling university-partner enrollment data —
staging → intermediate → marts, with sentinel-aware foreign keys, tests,
and a governed metrics layer. Runs entirely against a local **DuckDB**
file, no warehouse account needed.

This mirrors the shape of the enrollment data-platform work I do at
Risepoint (Bronze/Silver/Gold dbt pipeline, governed partner-facing
metrics, FERPA-aware multi-tenant isolation), rebuilt from scratch here
on fully synthetic data — no real partner or student data is used
anywhere in this repo.

## Data model

```
seeds/                     synthetic CSVs: partners, programs, students, enrollments
        │
        ▼
models/staging/            1:1 with seeds, light cleaning + type casting;
                            FKs coalesced to an 'UNKNOWN' sentinel instead
                            of NULL (macros/sentinel_fk.sql)
        │
        ▼
models/intermediate/       enrollment status business logic centralized
                            once (macros/enrollment_status_flags.sql)
        │
        ▼
models/marts/               dim_partner, dim_program, dim_student, dim_date,
                            fact_enrollment, and mart_enrollment_metrics —
                            the governed semantic layer partner-facing
                            reporting should query directly
```

## Why sentinel FKs instead of NULL

`stg_enrollments` coalesces `student_id`/`program_id`/`partner_id` to an
explicit `'UNKNOWN'` value rather than leaving orphaned foreign keys as
NULL. This means:

- Inner joins don't silently drop orphaned rows
- "How many enrollments point at a missing partner?" is a normal
  `where partner_id = 'UNKNOWN'` query instead of a NULL-handling special case
- dbt's `relationships` test surfaces exactly which rows are orphaned,
  rather than passing silently because NULLs are excluded by default

## Why the status flags are centralized

`int_enrollment_status_flags.sql` is the single place `is_new` /
`is_melted` / `is_billed` / `is_month_end_active` are defined. Every
downstream mart and every partner-facing report reads these flags rather
than re-deriving "what counts as active" independently — this is the
governed-metrics pattern from the semantic layer bullet on my resume,
applied here to synthetic data.

## Setup

```bash
pip install -r requirements.txt
cp profiles.yml.example ~/.dbt/profiles.yml   # or set DBT_PROFILES_DIR=.
python scripts/generate_seeds.py              # regenerate seeds if needed
dbt deps
```

## Run

```bash
dbt seed     # load the synthetic CSVs into DuckDB
dbt build    # run models + tests
```

Explore the result:

```bash
dbt docs generate
dbt docs serve
```

## Tests

- Generic tests: `unique`/`not_null` on all primary keys, `relationships`
  between fact and dimensions, `accepted_values` on enrollment status
- Singular test (`tests/assert_no_overlapping_status_flags.sql`): asserts
  no enrollment record is flagged both `is_new` and `is_billed`
  simultaneously — catches a regression in the status-flag macros before
  it reaches the mart

## Migrating to a real warehouse

Swap `profiles.yml`'s `type: duckdb` block for `type: databricks` or
`type: snowflake` — every model/macro/test here is written in portable
dbt SQL and doesn't need to change.

## Tech stack

`dbt-core` · `dbt-duckdb` · `dbt_utils` · DuckDB
