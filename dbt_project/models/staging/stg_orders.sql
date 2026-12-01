select
    id::text as id,

    date::timestamp as order_dt,
    lastchangedate::date as last_change_dt,

    supplierarticle::text as supplier_article,
    techsize::text as tech_size,
    barcode::text as barcode,

    quantity::integer as quantity,

    totalprice::numeric(14, 2) as total_price,
    discountpercent::numeric(5, 2) as discount_percent,

    warehousename::text as warehouse_name,
    oblast::text as oblast,

    odid::text as od_id,
    nmid::text as nm_id,
    gnumber::text as g_number,

    subject::text as subject,
    category::text as category,
    brand::text as brand,

    iscancel::boolean as is_cancel,
    cancel_dt::date as cancel_dt

from {{ source('raw', 'orders') }}