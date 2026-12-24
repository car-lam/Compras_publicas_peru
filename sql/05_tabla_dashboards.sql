create or replace temp view main as
select *
from read_csv('datos/crudos/*/main.csv');

create or replace temp view awards as
select *
from read_csv('datos/crudos/*/awards.csv');

create or replace temp view tc as
select *
from read_csv('datos/limpios/tipo_cambio.csv');

create or replace temp view parties as
select *
from read_csv('datos/crudos/*/parties.csv');

.mode line
.print 'Descripción - main'
select * from main limit 1;

.print 'Descripción - awards'
select * from awards limit 1;

.print 'Descripción - tc'
select * from tc limit 1;

.print 'Descripción - parties'
select * from parties limit 1;


.mode duckbox
create or replace temp view dashboard as
with departamentos as (
    select main_ocid, any_value(address_department) as departamento
    from parties
    where roles like '%buyer%'   
    group by main_ocid           
),
awards_soles as (
    select 
        m.ocid,
        (m.tender_datepublished::string)[1:10]::date as fecha_convocatoria,
        d.departamento as departamento,
        m.tender_mainProcurementCategory as categoria,
        a.value_currency as moneda,
        case
            when a.value_currency = 'PEN'
            then round(value_amount, 2)::decimal(18,2)

            when (
                a.value_currency = 'USD' or
                a.value_currency = 'EUR'
            )
            then round(value_amount * soles_por_unidad, 2)::decimal(18,2)

            else null

        end as monto_soles
    from awards as a

    join main as m
    on m.ocid = a.main_ocid

    left join departamentos as d
    on d.main_ocid = a.main_ocid

    asof left join tc
    on a.value_currency = tc.moneda
    and (a.date::string)[1:10]::date >= tc.fecha

    where
         (m.tender_datepublished::string)[1:10]::date >= '2024-01-01'
)
select * from awards_soles;

copy dashboard to 'datos/limpios/dashboard.csv' (header, delimiter ',');

select
    count() as cantidad,
    sum(monto_soles) as total,
    count(distinct departamento) as departamentos,
    count(*) filter (where departamento is null) as sin_departamento,
    count(*) filter (where monto_soles is null) as sin_convertir
from dashboard;


