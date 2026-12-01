with data_agg as (
    select
        s.rrd_id,
        s.shk_id,

        coalesce(s.barcode, 'UNKNOWN') as barcode,

        s.doc_type_name,
        s.supplier_oper_name,

        s.operation_date,
        s.order_dt,
        s.sale_dt,

        s.quantity,
        s.return_amount,

        s.retail_price,
        s.sale_percent,

        s.retail_price_withdisc_rub,
        s.commission_percent,

        s.ppvz_for_pay,
        s.ppvz_sales_commission,
        s.ppvz_vw,
        s.ppvz_reward,
        s.ppvz_vw_nds,

        s.delivery_rub,

        s.gi_id,
        s.gi_box_type_name,

        s.bonus_type_name,
        s.penalty,
        s.additional_payment,

        s.realizationreport_id,
        s.rid,
        s.srid,
        s.nm_id,
        s.sa_name,

        s.load_date,
        s.report_date_from,
        s.report_date_to,

        s.delivery_amount,

        s.stock_name,
        s.site_country,
        s.ppvz_office_id,

        s.supplier_promo,

        s.ppvz_spp_prc,
        s.ppvz_kvw_prc_base,
        s.ppvz_kvw_prc

    from {{ ref('stg_report') }} s
    left join {{ ref('int_nomenclature') }} n
        on s.barcode = n.barcode
    where s.operation_date >= '{{ var("sales_start_date") }}'
)

select
    operation_date,
    barcode,
    stock_name,

    sum(
        case
            when supplier_oper_name in (
                'Продажа',
                'Корректная продажа',
                'Сторно возвратов'
            )
            then quantity
            else 0
        end
    ) as sales_qty,

    sum(
        case
            when supplier_oper_name in (
                'Возврат',
                'Сторно продаж',
                'Корректный возврат'
            )
            then quantity
            else 0
        end
    ) as return_qty,

    sum(
        case
            when supplier_oper_name in (
                'Продажа',
                'Корректная продажа',
                'Сторно возвратов'
            )
            then retail_price_withdisc_rub
            else 0
        end
    ) as sales_retail_price_withdisc_rub,

    sum(
        case
            when supplier_oper_name in (
                'Возврат',
                'Сторно продаж',
                'Корректный возврат'
            )
            then retail_price_withdisc_rub
            else 0
        end
    ) as return_retail_price_withdisc_rub,

    sum(
        case
            when supplier_oper_name in (
                'Продажа',
                'Корректная продажа',
                'Сторно возвратов'
            )
            then ppvz_for_pay
            else 0
        end
    ) as sales_for_pay,

    sum(
        case
            when supplier_oper_name in (
                'Возврат',
                'Сторно продаж',
                'Корректный возврат'
            )
            then ppvz_for_pay
            else 0
        end
    ) as return_for_pay,

    sum(ppvz_vw) as ppvz_vw,
    sum(ppvz_reward) as ppvz_reward,
    sum(ppvz_vw_nds) as ppvz_vw_nds,

    sum(
        case
            when supplier_oper_name in (
                'Логистика',
                'Оплата брака'
            )
            then delivery_rub
            else 0
        end
    ) as logistics_expense,

    sum(
        case
            when supplier_oper_name = 'Логистика сторно'
            then delivery_rub
            else 0
        end
    ) as logistics_storno,
    
    sum(
        case
            when supplier_oper_name in (
                'Штрафы',
                'Штрафы и доплаты',
                'Штраф МП',
                'Штраф'
            )
            then penalty
            else 0
        end
    ) as penalties

from data_agg
group by operation_date, barcode, stock_name