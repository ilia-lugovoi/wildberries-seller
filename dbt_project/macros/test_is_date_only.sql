{% test is_date_only(model, column_name) %}

select *
from {{ model }}
-- Проверяем, появляется ли в строковом представлении даты время (наличие паттерна времени ЧЧ:ММ)
where cast({{ column_name }} as text) ~ '\d{2}:\d{2}'
{% endtest %}