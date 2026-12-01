{% set max_date = get_max_sale_date() %}

select
    s.last_change_date,
    coalesce(s.barcode, 'UNKNOWN') as barcode,

    s.warehouse_name,

    s.quantity,
    s.in_way_to_client,
    s.in_way_from_client,

    case
        when n.barcode is null then 1
        else 0
    end as is_orphan

from {{ ref('stg_stock') }} s
left join {{ ref('int_nomenclature') }} n
     on s.barcode = n.barcode
where s.last_change_date >= '{{ var("sales_start_date") }}'
    and s.last_change_date <= '{{ max_date }}'