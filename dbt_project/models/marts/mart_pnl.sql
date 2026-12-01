with prep_data as (
    select
        da.operation_date,
        da.barcode,
        da.stock_name,

        da.sales_qty,
        da.return_qty,
        da.sales_qty - da.return_qty as net_sales_qty,

        da.sales_retail_price_withdisc_rub,
        da.return_retail_price_withdisc_rub,

        da.sales_retail_price_withdisc_rub
            - da.return_retail_price_withdisc_rub
            as net_retail_price_withdisc_rub,

        da.sales_for_pay,
        da.return_for_pay,

        da.sales_for_pay - da.return_for_pay as net_for_pay,

        coalesce(c.cost_price, 0) * (da.sales_qty - da.return_qty) as cogs,

        (da.sales_retail_price_withdisc_rub - da.return_retail_price_withdisc_rub)
            - (da.sales_for_pay - da.return_for_pay)
            as wb_commission,

        da.ppvz_vw + da.ppvz_vw_nds as wb_net_fee,
        da.ppvz_reward as pvz_reward,

        da.logistics_expense - da.logistics_storno as net_logistics,

        coalesce(da.penalties, 0) as penalties

    from {{ ref('int_pnl') }} da
    left join {{ ref('stg_cost_price') }} c
        on da.barcode = c.barcode
)

select
    operation_date,
    barcode,
    stock_name,

    sales_qty,
    return_qty,
    net_sales_qty,

    sales_retail_price_withdisc_rub,
    return_retail_price_withdisc_rub,
    net_retail_price_withdisc_rub,

    cogs,

    net_retail_price_withdisc_rub - cogs as gross_profit_m1,

    sales_for_pay,
    return_for_pay,
    net_for_pay,

    wb_commission,
    wb_net_fee,
    pvz_reward,
    wb_commission - (wb_net_fee + pvz_reward) as spp_and_adjustments,
    net_logistics,
    penalties,

    net_for_pay
        - cogs
        - net_logistics
        - penalties
        as gross_profit_m2

from prep_data