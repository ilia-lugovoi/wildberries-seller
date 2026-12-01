select
    s.id,
    s.sale_dt,
    coalesce(s.barcode, 'UNKNOWN') as barcode,

    s.geo_parent,
    s.region,
    g.region_normalized,
    s.warehouse_name,

    -- quantity здесь и далее — флаг направления: 1 = продажа, -1 = возврат, 0 = сбой лога.
    -- Это НЕ количество штук. Штуки в исходных данных не различаются (1 строка = 1 операция).
    case
        when s.is_realization = false or s.finished_price = 0 or s.finished_price is null then 0
        when s.finished_price < 0 or s.quantity < 0 then -1
        else 1
    end as quantity,

    abs(s.finished_price)as finished_price, 
    abs(s.for_pay) as for_pay,

    n.logistics_price,
    n.base_storage_cost
    
from {{ ref('stg_sales') }} s
left join {{ ref('geo_mapping') }} g
    on s.region = g.region
    and s.geo_parent = g.geo_parent
left join {{ ref('int_nomenclature') }} n
     on s.barcode = n.barcode
where s.sale_dt >= '{{ var("sales_start_date") }}'