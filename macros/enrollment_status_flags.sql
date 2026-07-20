{% macro is_new_enrollment(status_column) -%}
    case when {{ status_column }} in ('applied', 'admitted', 'enrolled') then true else false end
{%- endmacro %}

{% macro is_melted_enrollment(status_column) -%}
    {#- "Melt" = admitted/enrolled but didn't convert to an active student. -#}
    case when {{ status_column }} in ('melted', 'withdrawn') then true else false end
{%- endmacro %}

{% macro is_billed_enrollment(status_column) -%}
    case when {{ status_column }} in ('active', 'graduated') then true else false end
{%- endmacro %}

{% macro is_month_end_active(status_column) -%}
    case when {{ status_column }} = 'active' then true else false end
{%- endmacro %}
