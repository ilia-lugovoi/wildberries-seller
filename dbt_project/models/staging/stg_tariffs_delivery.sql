select
    subject::text as subject,
    date::date as valid_from,
    процент_комиссии::numeric(5, 2) as fbo_commission_pnt,
    процент_комиссии_по_fbs::numeric(5, 2) as fbs_commission_pnt,
    cтоимость_логистики::numeric(14, 2) as logistics_price,
    базовая_стоимость_хранения::numeric(14, 2) as base_storage_cost,
    платная_приёмка__едтовара::numeric(14, 2) as paid_goods_acceptance,
    расчёт_по_фактическим_габаритам_т::numeric(14, 2) as calculate_on_actual_dimensions

from {{ source('raw', 'tariffs_delivery') }}