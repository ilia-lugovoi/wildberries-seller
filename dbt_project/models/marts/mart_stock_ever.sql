select distinct barcode
from {{ ref('int_stock') }}
where barcode is not null