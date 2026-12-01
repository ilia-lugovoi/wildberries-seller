select
    supplierarticle as supplier_article,
    subject,
    category,
    brand,
    barcode::text as barcode,

    размер::text as size,
    рекомендуемая_цена::numeric as rec_price,
    цвет as color,
    страна_производства as orig_country,

    объем_товара as cargo_volume


from {{ source('raw', 'nomenclature') }}