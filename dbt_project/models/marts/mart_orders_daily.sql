with merge_cost_price as (
    select
        o.*,
        c.cost_price
    from {{ ref('int_orders') }} o
    left join {{ ref('stg_cost_price') }} c
        on o.barcode = c.barcode
),

orders_agg as (
    select
        order_dt,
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
                when is_cancel = true then cancel_dt::date - order_dt 
                else null 
            end
        ) as days_before_cancel

    from merge_cost_price
    group by order_dt, barcode, warehouse_name
),

orders_with_stock as (
    select
        o.order_dt,
        o.barcode,
        o.warehouse_name,

        (coalesce(ms.has_stock_on_order, 0))::boolean as raw_has_stock_on_order,
        (case when se.barcode is not null then 1 else 0 end)::boolean as has_ever_stock_record,

        o.orders_qty,
        o.return_qty,
        o.net_orders_qty,
        
        o.total_finished_price,
        
        o.return_finished_price,

        o.net_finished_price,
        o.net_cogs,
        o.net_finished_price - o.net_cogs as gross_profit_m1,

        o.days_before_cancel::numeric(7, 2) as days_before_cancel

    from orders_agg o
    left join {{ ref('mart_stock_near_order') }} ms
        on o.barcode = ms.barcode
        and o.order_dt = ms.order_dt
    left join {{ ref('mart_stock_ever') }} se
        on o.barcode = se.barcode
),

final_calc as (
    select
        *,
        -- протягивает TRUE до конца
        bool_or(raw_has_stock_on_order) over (
            partition by barcode 
            order by order_dt 
            rows between unbounded preceding and current row
        ) as has_stock_on_order
    from orders_with_stock
)

select
    order_dt,
    barcode,
    warehouse_name,

    case
        when has_stock_on_order = true then 'FBO'
        when has_stock_on_order = false then 'FBS'
        else 'Неизвестно'
    end as shipping_model,

    orders_qty,
    return_qty,
    net_orders_qty,

    total_finished_price,
    return_finished_price,
    net_finished_price,

    net_cogs,
    gross_profit_m1,

    days_before_cancel

from final_calc