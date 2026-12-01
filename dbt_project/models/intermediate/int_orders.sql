{% set max_date = get_max_sale_date() %}

select
    o.id,
    o.order_dt::date as order_dt,
    coalesce(o.barcode, 'UNKNOWN') as barcode,

    o.total_price,
    coalesce(o.discount_percent, 0) as discount_percent,

    o.warehouse_name,
    o.oblast,

    o.od_id,
    o.nm_id,
    o.g_number,
    
    o.is_cancel::boolean as is_cancel,
    o.cancel_dt

from {{ ref('stg_orders') }} o
where o.order_dt::date >= '{{ var("sales_start_date") }}'::date -- Сравниваем даты с датами
    and o.order_dt::date <= '{{ max_date }}'::date