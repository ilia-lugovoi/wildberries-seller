-- для каждого (barcode, sale_dt) — был ли остаток в окне 3 дня
select
    s.barcode,
    s.sale_dt,
    coalesce(max(case when i.total_stock > 0 then 1 else 0 end), 0) as has_stock_on_sale
from (select distinct barcode, sale_dt from {{ ref('int_sales') }}) s
left join {{ ref('mart_warehouse_inventory_daily') }} i
    on i.barcode = s.barcode
    and i.last_change_date between s.sale_dt - interval '14 day' and s.sale_dt
group by s.barcode, s.sale_dt