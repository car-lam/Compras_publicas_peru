CREATE OR REPLACE TEMP VIEW main AS
SELECT * FROM read_csv('datos/crudos/*/main.csv',
                       all_varchar = true, union_by_name = true, filename = true);

CREATE OR REPLACE TEMP VIEW awards AS
SELECT * FROM read_csv('datos/crudos/*/awards.csv',
                       all_varchar = true, union_by_name = true, filename = true);

CREATE OR REPLACE TEMP VIEW tender_items AS
SELECT * FROM read_csv('datos/crudos/*/tender_items.csv',
                       all_varchar = true, union_by_name = true, filename = true);
-- SELECT tender_datePublished[0:4] as year, COUNT() as cantidad from main
-- group by year
-- order by year;

-- SELECT filename, COUNT() from main
-- group by filename
-- order by filename;

.mode line
select * from main
limit 1;
.mode duckbox

-- select ocid, count() as cantidad from main
-- group by ocid
-- having cantidad > 1;


-- select tender_procurementMethodDetails, count() as cuenta from main
-- group by tender_procurementMethodDetails
-- order by cuenta DESC
-- limit 10;

-- select tender_mainProcurementCategory, median(tender_value_amount_PEN::decimal), count()
-- from main
-- group by tender_mainProcurementCategory;

-- select tender_procurementmethoddetails as tipo_de_proceso,
--     count() as total,
--     count() filter (where tender_value_amount::decimal = 0) as en_cero,
--     round(100 * en_cero/total::decimal) as porcentaje
-- from main
-- group by tipo_de_proceso
-- order by tipo_de_proceso;

-- select buyer_name, count() from main
-- group by buyer_name
-- order by count() desc
-- limit 10;

-- select buyer_name, sum(tender_value_amount::DECIMAL) as monto from main
-- group by buyer_name
-- order by monto desc
-- limit 10;

-- select count()
-- from main
-- left join awards
-- on ocid = main_ocid
-- where main_ocid is null;

select sum(tender_value_amount::decimal) from main;

select sum(tender_value_amount::decimal)
from main
inner join tender_items
on ocid = main_ocid; 

