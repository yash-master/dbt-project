# dbt-project

Enterprise-grade dbt patterns demonstrating versioned macros, modular models, and a governed ELT flow intended for Databricks/Delta Lake and Snowflake backends.

Highlights
- Reusable dbt macros for surrogate key generation, sentinel-aware FK resolution, and watermark-based incremental models.
- Example Bronze → Silver → Gold pipeline with audit metadata and lineage-preserving design.
- Tests and CI: example GitHub Actions workflow for dbt run/test and dbt docs site generation.

Quickstart
1. Install dbt and dependencies (see packages.yml).
2. Configure profiles.yml for your target (Databricks / Snowflake).
3. Run: dbt deps && dbt seed && dbt run && dbt test && dbt docs generate

Why this repo
This repository showcases disciplined transformation patterns used to replace undocumented legacy logic with audited, versioned dbt macros — suitable as a portfolio piece for Senior Data Engineering roles.

Topics: dbt, databricks, delta-lake, dbt-macros, eltl

--
Suggested repo description: "dbt patterns and macros for governed Lakehouse ELT (Databricks / Snowflake)."
Suggested topics (add via GitHub UI or API): dbt,databricks,delta-lake,etl,elt,governance
