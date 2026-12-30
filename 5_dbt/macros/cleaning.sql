{# Raw files store blanks as '' or the word NULL. Turn both into real nulls. #}
{% macro clean_text(col) -%}
nullif(nullif(trim({{ col }}), ''), 'NULL')
{%- endmacro %}

{# Raw dates are text such as 02-10-2017 10:56 (day first). #}
{% macro parse_ts(col) -%}
{%- if target.type == 'snowflake' -%}
to_timestamp_ntz({{ clean_text(col) }}, 'DD-MM-YYYY HH24:MI')
{%- else -%}
strptime({{ clean_text(col) }}, '%d-%m-%Y %H:%M')
{%- endif -%}
{%- endmacro %}
