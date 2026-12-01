with sales_agg as (
    select
        sale_dt,
        barcode,
        geo_parent,
        region_normalized,
        warehouse_name,

        sum(case when quantity > 0 then 1 else 0 end) as sales_qty,
        sum(case when quantity < 0 then 1 else 0 end) as returns_qty,
        sum(quantity) as net_sales_qty,
        sum(case when quantity = 0 then 1 else 0 end) as cancelled_qty,

        sum(case when quantity > 0 then finished_price else 0 end) as gross_revenue,
        sum(case when quantity < 0 then finished_price else 0 end) as returns_amount,

        sum(case when quantity > 0 then for_pay else 0 end) as gross_for_pay,
        sum(case when quantity < 0 then for_pay else 0 end) as returns_for_pay,

        sum(case when quantity > 0 then logistics_price else 0 end) as logistics_price,
        sum(case when quantity = 0 then logistics_price else 0 end) as cancelled_logistics,
        sum(case when quantity < 0 then 50 else 0 end) as return_logistics_price
        
    from {{ ref('int_sales') }}
    group by sale_dt, barcode, geo_parent, region_normalized, warehouse_name
),

sales_with_stock as (
    select
        sa.sale_dt,
        sa.barcode,
        sa.geo_parent,
        sa.region_normalized,
        sa.warehouse_name,
        w.warehouse_group,

        (coalesce(ms.has_stock_on_sale, 0))::boolean as raw_has_stock_on_sale,
        (case when se.barcode is not null then 1 else 0 end)::boolean as has_ever_stock_record,

        sa.sales_qty,
        sa.returns_qty,
        sa.net_sales_qty,
        sa.cancelled_qty,

        sa.gross_revenue,
        sa.returns_amount,

        sa.gross_revenue - sa.returns_amount as net_revenue,
        c.cost_price * sa.net_sales_qty as rev_cogs,

        sa.gross_revenue - sa.returns_amount - c.cost_price * sa.net_sales_qty as gross_profit_m1,

        (sa.gross_revenue - sa.returns_amount) - (sa.gross_for_pay - sa.returns_for_pay) as wb_commission,
        sa.gross_for_pay - sa.returns_for_pay as net_for_pay,

        sa.logistics_price + sa.cancelled_logistics + sa.return_logistics_price as net_logistics_price,
        (sa.gross_for_pay - sa.returns_for_pay) - c.cost_price * sa.net_sales_qty - (sa.logistics_price + sa.cancelled_logistics + sa.return_logistics_price) as gross_profit_m2

    from sales_agg sa
    left join {{ ref('mart_stock_near_sale') }} ms
        on sa.barcode = ms.barcode
        and sa.sale_dt = ms.sale_dt
    left join {{ ref('mart_stock_ever') }} se
        on sa.barcode = se.barcode
    left join {{ ref('stg_cost_price') }} c
        on sa.barcode = c.barcode
    left join {{ ref('warehouse_mapping') }} w
        on sa.warehouse_name = w.warehouse_name
),

final_calc as (
    select
        *,
        -- протягивает TRUE до конца
        bool_or(raw_has_stock_on_sale) over (
            partition by barcode 
            order by sale_dt 
            rows between unbounded preceding and current row
        ) as has_stock_on_sale
    from sales_with_stock
)

select
    sale_dt,
    barcode,
    geo_parent,
    region_normalized,
    warehouse_name,
    warehouse_group,

    case
        when has_stock_on_sale = true then 'FBO'
        when has_stock_on_sale = false then 'FBS'
        else 'Неизвестно'
    end as shipping_model,

    sales_qty,
    returns_qty,
    net_sales_qty,
    cancelled_qty,

    gross_revenue,
    returns_amount,
    net_revenue,
    
    rev_cogs,
    gross_profit_m1,

    wb_commission,
    net_for_pay,

    net_logistics_price,
    gross_profit_m2

from final_calc