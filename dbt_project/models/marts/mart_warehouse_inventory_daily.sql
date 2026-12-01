with stock_daily as (
    select
        last_change_date,
        barcode,
        warehouse_name,

        sum(quantity) as available_stock,
        sum(in_way_to_client) as in_way_to_client,
        sum(in_way_from_client) as in_way_from_client,
        sum(quantity) + sum(in_way_to_client) + sum(in_way_from_client) as total_stock

    from {{ ref('int_stock') }}
    group by
        last_change_date,
        barcode,
        warehouse_name

),

nomenclature as (
    select
        barcode,
        cargo_volume,
        base_storage_cost
    from {{ ref('dim_barcode') }}
)

select
    sd.last_change_date,
    sd.barcode,
    sd.warehouse_name,

    'FBO'::text as shipping_model,

    sd.available_stock,
    sd.in_way_to_client,
    sd.in_way_from_client,
    sd.total_stock,

    coalesce(cp.cost_price, 0) as cost_price,

    case
        when sd.available_stock > 0 then
            round(sd.available_stock * coalesce(cp.cost_price, 0), 2)
        else 0
    end as available_stock_cost,

    case
        when sd.in_way_to_client > 0 then
            round(sd.in_way_to_client * coalesce(cp.cost_price, 0), 2)
        else 0
    end as in_way_to_client_cost,

    case
        when sd.in_way_from_client > 0 then
            round(sd.in_way_from_client * coalesce(cp.cost_price, 0), 2)
        else 0
    end as in_way_from_client_cost,

    case
        when sd.total_stock > 0 then
            round(sd.total_stock * coalesce(cp.cost_price, 0), 2)
        else 0
    end as total_stock_cost,

    round(
        (coalesce(sd.available_stock, 0) * coalesce(n.cargo_volume, 0))::numeric,
    2) as total_available_volume,

    round(
        (coalesce(sd.available_stock, 0) * coalesce(n.cargo_volume, 0) * coalesce(n.base_storage_cost, 0))::numeric,
    2) as storage_cost_daily

from stock_daily sd
left join {{ ref('stg_cost_price') }} cp
    on sd.barcode = cp.barcode
left join nomenclature n 
    on sd.barcode = n.barcode