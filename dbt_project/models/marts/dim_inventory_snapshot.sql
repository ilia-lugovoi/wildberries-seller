with snapshot_stats as (

    select
        last_change_date,

        count(*) as rows_count,
        count(distinct barcode) as barcodes_count,
        sum(coalesce(total_stock, 0)) as total_stock

    from {{ ref('mart_warehouse_inventory_daily') }}
    where last_change_date is not null
    group by last_change_date

)

select
    s.last_change_date,

    case
        when s.total_stock = 0 then false
        when s.rows_count < 300 then false
        when s.barcodes_count < 100 then false
        when i.invalid_date is not null then false -- дата найдена в seed
        else true
    end as is_valid_snapshot

from snapshot_stats s
left join {{ ref('invalid_inventory_snapshots') }} i
    on s.last_change_date = i.invalid_date::date