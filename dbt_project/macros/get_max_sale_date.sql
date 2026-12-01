{% macro get_max_sale_date() %}

  {% set query %}

    select max(sale_dt) from {{ ref('stg_sales') }}
  {% endset %}
  
  {% if execute %}

    {% set result = run_query(query).columns[0].values()[0] %}

    {{ return(result) }}
  {% else %}
  
    {{ return('2022-01-01') }} {# Заглушка для этапа парсинга #}
  {% endif %}
{% endmacro %}