CREATE OR REPLACE TEMP VIEW main AS
SELECT * FROM read_csv('datos/crudos/*/main.csv',
                       all_varchar = true, union_by_name = true, filename = true);

CREATE OR REPLACE TEMP VIEW tender_items AS
SELECT * FROM read_csv('datos/crudos/*/tender_items.csv',
                       all_varchar = true, union_by_name = true, filename = true);

CREATE OR REPLACE TEMP VIEW awards AS
SELECT * FROM read_csv('datos/crudos/*/awards.csv',
                       all_varchar = true, union_by_name = true, filename = true);

CREATE OR REPLACE TEMP VIEW awards_suppliers AS
SELECT * FROM read_csv('datos/crudos/*/awards_suppliers.csv',
                       all_varchar = true, union_by_name = true, filename = true);

CREATE OR REPLACE TEMP VIEW parties AS
SELECT * FROM read_csv('datos/crudos/*/parties.csv',
                       all_varchar = true, union_by_name = true, filename = true);

.mode line
.print 'Descripción general - main'
select * from main
limit 1;

.print 'Descripción general - tender_items'
select * from tender_items
limit 1;

.print 'Descripción general - awards'
select * from awards
limit 1;
.mode duckbox

.print 'Se considera desierto aquel proceso en el que todos sus ítems están desiertos, es decir,'
.print 'Aquellos procesos que han sido abandonados en su totalidad'

.print '9. Porcentaje de procesos desiertos por mes.'
with solo_desierto as (
    select
        main_ocid,
        count() filter (statusDetails = 'DESIERTO') as items_desiertos,
        count() as items_total,
        items_desiertos = items_total as es_desierto
    from tender_items
    group by main_ocid
)
select
    tender_datePublished[1:7] as mes,
    count() as total,
    count() filter (es_desierto) as procesos_desiertos,
    round(100 * procesos_desiertos / total, 1) as porcentaje
from solo_desierto
join main on ocid = main_ocid
where tender_datePublished[1:4]::int >= 2024
group by mes
order by mes;

.print '10. Días entre convocatoria y primera adjudicación'
with primeras_fechas as (
    select
        tender_procurementmethoddetails,
        min(tender_datepublished[1:10]::date) as publicacion,
        min(awards.date[1:10]::date) as adjudicacion,
        adjudicacion - publicacion as dias_pasados
    from awards
    join main
    on main_ocid = ocid
    where tender_datePublished[1:4]::int >= 2024
    group by ocid, tender_procurementmethoddetails
)
select
    tender_procurementmethoddetails,
    count(dias_pasados) as n_procesos,
    median(dias_pasados) as mediana,
    quantile_cont(dias_pasados, 0.9) as p90
from primeras_fechas
group by tender_procurementmethoddetails
having n_procesos > 100
order by mediana desc;

.print 'Días pasados en negativo'
with primeras_fechas as (
    select
        tender_procurementmethoddetails,
        min(tender_datepublished[1:10]::date) as publicacion,
        min(awards.date[1:10]::date) as adjudicacion,
        adjudicacion - publicacion as dias_pasados
    from awards
    join main
    on main_ocid = ocid
    where tender_datepublished > '2024'
    group by ocid, tender_procurementmethoddetails
)
select
    count() filter (dias_pasados < 0)
from primeras_fechas;

.print '11. Los 3 proveedores con mayor monto adjudicado en cada departamento'
with departamentos as (   
    select
        main_ocid,
        any_value(address_department) as departamento
    from parties
    where roles like '%buyer%'
    group by main_ocid
),
montos as (               
    select
        departamento,
        s.id as proveedor_id,
        any_value(s.name) as proveedor,
        count() as adjudicaciones,
        sum(a.value_amount::decimal(18, 2)) as monto
    from awards as a
    join awards_suppliers as s on s.main_ocid = a.main_ocid and s.awards_id = a.id
    join main as m on m.ocid = a.main_ocid
    join departamentos as d on d.main_ocid = a.main_ocid
    where m.tender_datePublished[1:4]::int >= 2024
      and a.value_currency = 'PEN'
    group by departamento, proveedor_id
),
ranking as (              
    select
        *,
        row_number() over (partition by departamento order by monto desc) as puesto
    from montos
)
select
    departamento,
    puesto,
    proveedor,
    adjudicaciones,
    round(monto / 1e6, 1) as millones_soles
from ranking
where puesto <= 3
order by departamento, puesto;

.print '12. Convocatorias por mes con media móvil de 3 meses y variación contra el mismo mes del año anterior'
with cpm as (
    select
        tender_datePublished[1:7] as mes,
        count() as cantidad
    from main
    where tender_datePublished[1:7] between '2024-01' and '2026-09'
    group by mes
),
ventanas as (
    select
        mes,
        cantidad,
        avg(cantidad) over ultimos_3 as media_3_meses,
        count() over ultimos_3 as meses_en_media,
        lag(cantidad, 12) over (order by mes) as hace_un_anio
    from cpm
    window ultimos_3 as (order by mes rows between 2 preceding and current row)
)
select
    mes,
    cantidad,
    case when meses_en_media = 3 then round(media_3_meses, 1) end as media_movil,
    hace_un_anio,
    round(100 * (cantidad - hace_un_anio) / hace_un_anio, 1) as variacion_pct
from ventanas
order by mes desc;

.print '13. ¿Qué parte del monto de cada entidad se lleva su principal proveedor?'
with sab as (
    select 
        buyer_name as comprador,
        awards_suppliers.name as supplier,
        sum(value_amount::decimal) as monto
    from main
    join awards on ocid = main_ocid
    join awards_suppliers on awards.id = awards_suppliers.awards_id and awards.main_ocid = awards_suppliers.main_ocid
    group by buyer_name, awards_suppliers.name
)
select
    comprador,
    arg_max(supplier, monto) as principal_proveedor,
    max(monto) as max_monto
from sab
group by comprador
order by max_monto desc;

.print 'Comparación antes y después de la ley'
with montos as (
    select
        tender_mainProcurementCategory as tipo,
        median(tender_value_amount_PEN::decimal) as monto_mediana,
        tender_datepublished::date > '2025-04-22'::date as despues_ley
    from main
    group by tipo, tender_datepublished::date > '2025-04-22'::date
)
select *
from montos
order by despues_ley desc;
