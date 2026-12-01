with prep_orders as (
    select
        order_dt::date as order_dt,
        barcode
    from {{ ref('int_orders') }}
)

select
    po.barcode,
    po.order_dt,
    coalesce(max(case when i.total_stock > 0 then 1 else 0 end), 0) as has_stock_on_order
from (select distinct barcode, order_dt from prep_orders) po
left join {{ ref('mart_warehouse_inventory_daily') }} i
    on i.barcode = po.barcode
    and i.last_change_date between po.order_dt - interval '14 day' and po.order_dt
group by po.barcode, po.order_dt