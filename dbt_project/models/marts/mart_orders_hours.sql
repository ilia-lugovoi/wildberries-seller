with merge_cost_price as (
    select
        o.*,
        c.cost_price
    from {{ ref('int_orders_hours') }} o
    left join {{ ref('stg_cost_price') }} c
        on o.barcode = c.barcode
),

orders_agg as (
    select
        date_trunc('hour', order_dt) as order_dt,
        barcode,
        warehouse_name,

        count(*) as orders_qty,
        count(case when is_cancel = true then 1 end) as return_qty,
        count(case when is_cancel = false then 1 end) as net_orders_qty,

        sum(total_price * (100-discount_percent)/100.0)::numeric(14, 2) as total_finished_price,

        sum(case when is_cancel = true then total_price else 0 end * (100-discount_percent)/100.0)::numeric(14, 2) as return_finished_price,

        sum(case when is_cancel = false then total_price else 0 end * (100-discount_percent)/100.0)::numeric(14, 2) as net_finished_price,
        sum(case when is_cancel = false then cost_price else 0 end) as net_cogs,
        
        avg(
            case 
                when is_cancel = true then cancel_dt::date - order_dt::date 
                else null 
            end
        ) as days_before_cancel

    from merge_cost_price
    group by date_trunc('hour', order_dt), barcode, warehouse_name
)

select
    order_dt,
    barcode,
    warehouse_name,

    orders_qty,
    return_qty,
    net_orders_qty,

    total_finished_price,
    
    return_finished_price,

    net_finished_price,
    net_cogs,
    net_finished_price - net_cogs as gross_profit_m1,

    days_before_cancel::numeric(7, 2) as days_before_cancel

from orders_agg