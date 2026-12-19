CREATE OR REPLACE TEMP VIEW main AS
SELECT * FROM read_csv('datos/crudos/*/main.csv',
                       all_varchar = true, union_by_name = true, filename = true);

CREATE OR REPLACE TEMP VIEW awards AS
SELECT * FROM read_csv('datos/crudos/*/awards.csv',
                       all_varchar = true, union_by_name = true, filename = true);

CREATE OR REPLACE TEMP VIEW tender_items AS
SELECT * FROM read_csv('datos/crudos/*/tender_items.csv',
                       all_varchar = true, union_by_name = true, filename = true);

-- Procesos convocados desde 2024: es lo que usan los ejercicios 3 a 8.
-- monto: en soles. tender_value_amount_PEN a veces vale 0 aunque el original no,
-- así que si la moneda ya es PEN se usa el monto original.
CREATE OR REPLACE TEMP VIEW main_2024 AS
SELECT *,
    case when tender_value_currency = 'PEN' then tender_value_amount::decimal
         else tender_value_amount_PEN::decimal
    end as monto
FROM main
WHERE tender_datePublished[0:4]::int >= 2024;

.print '1. ¿Cuántos procesos hay en cada archivo anual? ¿Y por año de convocatoria?'

SELECT tender_datePublished[0:4] as year, COUNT() as cantidad from main
group by year
order by year;

SELECT filename, COUNT() from main
group by filename
order by filename;

.print '2. ¿Se repite algún ocid entre archivos?'
select ocid, count() as cantidad from main
group by ocid
having cantidad > 1;
.print 'No, no hay ningún ocid repetido, funciona bien como identificador único'

.print '3. ¿Cuáles son los 10 tipos de procedimiento más usados desde 2024?'
select
    tender_procurementMethodDetails,
    count() as cuenta,
    round(100 * cuenta / sum(cuenta) over (), 1) as porcentaje
from main_2024
group by tender_procurementMethodDetails
order by cuenta DESC
limit 10;

.print '4. ¿Cuántos procesos hay de bienes, servicios y obras, y cuál es su monto mediano?'
select
    tender_mainProcurementCategory as categoria,
    count() as procesos,
    round(100 * procesos / sum(procesos) over (), 1) as pct_procesos,
    median(monto) as monto_mediano,
    sum(monto) as monto_total,
    round(100 * monto_total / sum(monto_total) over (), 1) as pct_monto
from main_2024
group by categoria
order by monto_total desc;
.print 'Se usa la mediana para que el resultado sea más robusto ante outliers'

.print '5. ¿Qué porcentaje de procesos tiene monto 0, por tipo de procedimiento?'
.print '(solo tipos con al menos 100 procesos)'
select tender_procurementMethodDetails as tipo_de_proceso,
    count() as total,
    count() filter (where tender_value_amount::decimal = 0) as en_cero,
    round(100 * en_cero / total, 1) as porcentaje
from main_2024
group by tipo_de_proceso
having total >= 100
order by porcentaje DESC;

.print '¿Qué entidades usan la Adjudicación Selectiva?'
select buyer_name,
    count() as total,
    count() filter (where tender_value_amount::decimal = 0) as en_cero
from main_2024
where tender_procurementMethodDetails = 'Adjudicación Selectiva'
group by buyer_name
order by total desc;

.print '6. ¿Cuáles son las 10 entidades que más convocan? ¿Y las 10 con mayor monto?'
.print 'Entidades que más convocan'
select buyer_name, count() as procesos from main_2024
group by buyer_name
order by procesos desc
limit 10;

.print 'Entidades con mayor monto'
select buyer_name, count() as procesos, sum(monto) as monto_total from main_2024
group by buyer_name
order by monto_total desc
limit 10;

.print '7. ¿Cuántos procesos no tienen ninguna adjudicación?'
select count() as sin_adjudicacion
from main_2024
left join awards
on ocid = main_ocid
where main_ocid is null;

.print '8. Suma el monto de main con y sin join a tender_items. ¿Por qué no coincide?'
select sum(monto) as sin_join from main_2024;

select sum(monto) as con_join
from main_2024
inner join tender_items
on ocid = main_ocid;

.print 'El monto después del JOIN sale multiplicado. La razón es que un proceso de main puede tener'
.print 'varios ítems en tender_items, y su monto se repite una vez por cada ítem.'
