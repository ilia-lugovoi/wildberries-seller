select
    o.id,
    o.order_dt,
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