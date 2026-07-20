{% macro sentinel_fk(column_name, sentinel_value="'UNKNOWN'") -%}
    {#-
        Coalesces a nullable foreign key to an explicit sentinel value rather
        than leaving it NULL. This keeps join cardinality predictable (an
        inner join never silently drops orphaned rows) and makes "missing
        parent record" a queryable, testable value instead of an invisible
        NULL. Mirrors the sentinel-aware FK pattern used in the enrollment
        Gold layer at work, applied here to synthetic data.
    -#}
    coalesce(cast({{ column_name }} as varchar), {{ sentinel_value }})
{%- endmacro %}
