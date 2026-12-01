with nomenclature as (
    select
        supplier_article,
        barcode,
        subject,
        category,
        brand,
        size,
        size_group,
        rec_price,
        color,
        orig_country,
        cargo_volume,
        logistics_price,
        base_storage_cost
    from {{ ref('int_nomenclature') }}
),

cost_prices as (
    select
        barcode,
        cost_price
    from {{ ref('stg_cost_price') }}
),

fact_barcodes as (
    select distinct barcode from {{ ref('int_sales') }} where barcode is not null
    union
    select distinct barcode from {{ ref('int_stock') }} where barcode is not null
    union
    select distinct barcode from {{ ref('int_orders') }} where barcode is not null
    union
    select distinct barcode from {{ ref('int_pnl') }} where barcode is not null
    union
    select 'UNKNOWN' as barcode
),

final as (
    select
        coalesce(f.barcode, n.barcode) as barcode,
        
        -- Заменяем NULL на 'UNKNOWN' для текстовых полей
        coalesce(n.supplier_article, 'UNKNOWN') as supplier_article,
        coalesce(n.subject, 'UNKNOWN') as subject,
        coalesce(n.category, 'UNKNOWN') as category,
        coalesce(n.brand, 'UNKNOWN') as brand,
        coalesce(n.size, 'UNKNOWN') as size,
        coalesce(n.size_group, 'UNKNOWN') as size_group,
        coalesce(n.color, 'UNKNOWN') as color,
        coalesce(n.orig_country, 'UNKNOWN') as orig_country,
        
        -- Числовые поля (оставляем NULL, чтобы не было нулей, которые исказят средние)
        n.rec_price,
        n.cargo_volume,
        n.logistics_price,
        n.base_storage_cost,
        c.cost_price,
        
        -- Если barcode есть в фактах, но нет в номенклатуре = сирота
        case
            when n.barcode is null then 1
            else 0
        end::boolean as is_orphan
        
    from fact_barcodes f
    left join nomenclature n on f.barcode = n.barcode
    left join cost_prices c on f.barcode = c.barcode
)

select * from final