select
    id::text as id,

    date::date as sale_dt,
    lastchangedate::date as last_change_dt,

    supplierarticle::text as supplier_article,
    techsize::text as tech_size,
    barcode::text as barcode,

    quantity::integer as quantity,

    totalprice::numeric(14, 2) as total_price,
    discountpercent::numeric(5, 2) as discount_percent,

    issupply::boolean as is_supply,
    isrealization::boolean as is_realization,

    promocodediscount::numeric(14, 2) as promocode_discount,

    warehousename::text as warehouse_name,
    countryname::text as country,
    oblastokrugname::text as geo_parent,
    regionname::text as region,

    saleid::text as sale_id,
    odid::text as od_id,

    finishedprice::numeric(14, 2) as finished_price,
    pricewithdisc::numeric(14, 2) as price_with_disc,
    forpay::numeric(14, 2) as for_pay,

    nmid::text as nm_id,

    subject::text as subject,
    category::text as category,
    brand::text as brand,

    srid::text as sr_id

from {{ source('raw', 'sales') }}