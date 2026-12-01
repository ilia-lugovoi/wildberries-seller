with inventory_daily as (
    select
        w.last_change_date as date,
        w.barcode,

        sum(w.available_stock_cost) as available_stock_cost,
        sum(w.available_stock) as available_stock,
        
        sum(w.storage_cost_daily) as storage_cost_daily
        
    from {{ ref('mart_warehouse_inventory_daily') }} w
    group by 1, 2
),

sales_daily as (
    select
        sale_dt as date,
        barcode,

        sum(net_sales_qty) as net_sales_qty,
        sum(net_revenue) as net_revenue,
        sum(gross_profit_m2) as gross_profit_m2
        
    from {{ ref('mart_sales_daily') }}
    group by 1, 2
),

orders_daily as (
    select
        order_dt as date,
        barcode,

        sum(orders_qty) as orders_qty
        
    from {{ ref('mart_orders_daily') }}
    group by 1, 2
)

select
    coalesce(i.date, s.date, o.date) as date,
    coalesce(i.barcode, s.barcode, o.barcode) as barcode,

    coalesce(i.available_stock_cost, 0) as available_stock_cost,
    coalesce(i.available_stock, 0) as available_stock,
    coalesce(i.storage_cost_daily, 0) as storage_cost_daily,

    coalesce(s.net_sales_qty, 0) as net_sales_qty,
    coalesce(s.net_revenue, 0) as net_revenue,
    coalesce(s.gross_profit_m2, 0) as gross_profit_m2,

    coalesce(o.orders_qty, 0) as orders_qty

from inventory_daily i
full outer join sales_daily s 
    on i.date = s.date
    and i.barcode = s.barcode
full outer join orders_daily o
    on i.date = o.date
    and i.barcode = o.barcode 