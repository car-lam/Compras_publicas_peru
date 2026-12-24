create or replace temp view main as
select * from read_csv('datos/crudos/*/main.csv');

create or replace temp view awards as
select * from read_csv('datos/crudos/*/awards.csv');

create or replace temp view tipo_cambio as
select * from read_csv('datos/limpios/tipo_cambio.csv');

.mode line
.print 'Descripción - awards'
select * from awards limit 1;
.print 'Descripción - tipo_cambio'
select * from tipo_cambio limit 1;

.mode duckbox
with awards_soles as (
    select 
        ((m.tender_datepublished::string)[1:10])::date as fecha,
        a.value_currency as moneda,
        case
            when
            a.value_currency = 'PEN'
            then
            round(value_amount, 2) 

            when
            a.value_currency = 'USD' or
            a.value_currency = 'EUR'
            then
            round(value_amount * soles_por_unidad, 2)

            else NULL

        end as monto_soles

    from awards as a
    join main as m
        on m.ocid = a.main_ocid
    asof left join tipo_cambio as tc
        on a.value_currency = tc.moneda
        and a.date >= tc.fecha
    where
        ((m.tender_datepublished::string)[1:10])::date >= '2024-01-01'
)
select
    moneda,
    count() as adjudicaciones,
    round(sum(monto_soles), 2) as total_en_soles
from awards_soles
group by moneda
order by adjudicaciones desc;
