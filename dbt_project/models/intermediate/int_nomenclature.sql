with tariffs_dedup as (
    -- Тарифы в тестовом датасете не имеют истории.
    -- В проде — SCD Type 2 / dbt snapshot, join по дате продажи.
    select
        subject,
        fbo_commission_pnt,
        fbs_commission_pnt,
        logistics_price,
        base_storage_cost,
        valid_from
    from (
        select
            t.*,
            row_number() over (
                partition by subject
                order by valid_from desc
            ) as rn
        from {{ ref('stg_tariffs_delivery') }} t
    ) ranked
    where rn = 1
)

select
    n.supplier_article,
    n.barcode,
    n.subject,
    n.category,
    n.brand,
    n.size,
    n.rec_price,
    n.color,
    n.orig_country,
    n.cargo_volume,
    m.size_group,
    t.fbo_commission_pnt,
    t.fbs_commission_pnt,
    t.logistics_price,
    t.base_storage_cost

from {{ ref('stg_nomenclature') }} n
left join {{ ref('size_mapping') }} m
    on n.size = m.size
left join tariffs_dedup t
    on n.subject = t.subject