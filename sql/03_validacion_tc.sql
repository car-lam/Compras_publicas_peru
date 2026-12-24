create or replace temp view main as
select *
from read_csv('datos/crudos/*/main.csv');

create or replace temp view awards as
select *
from read_csv('datos/crudos/*/awards.csv');

create or replace temp view tipo_cambio as
select *
from read_csv('datos/limpios/tipo_cambio.csv');

.mode line
.print 'Vista general - main'
select * from main limit 1;
.print 'Vista general - main'
select * from awards limit 1;
.print 'Vista general - tipo_cambio'
select * from tipo_cambio limit 1;

.mode duckbox
with procesos as (
    select
        tender_datepublished[1:10]::date as fecha,
        tender_value_currency as moneda,
        tender_value_amount::decimal as monto,
        tender_value_amount_PEN::decimal as monto_soles,
    from main
    where
        fecha >= '2024-01-01' and
        (moneda = 'USD' or moneda = 'EUR') 
),
comparativa_tc as (
    select 
        p.moneda as moneda,
        monto * soles_por_unidad as monto_soles_calculado,
        (monto_soles - monto_soles_calculado) / monto_soles_calculado * 100 as diferencia_porcentual
    from procesos as p
    asof join tipo_cambio as tc
        on p.moneda = tc.moneda
        and p.fecha >= tc.fecha 
    where
        monto != 0 and
        monto_soles != 0
)
select
    moneda,
    count() as cantidad,
    median(diferencia_porcentual) as mediana,
    quantile_cont(diferencia_porcentual, 0.95) as q95,
    quantile_cont(diferencia_porcentual, 0.05) as q05,
    count() filter (
        where abs(diferencia_porcentual) <= 1
    ) as uno_porciento
from comparativa_tc
group by moneda;
    

with procesos as (
    select
        tender_datepublished[1:10]::date as fecha,
        tender_value_currency as moneda,
        tender_value_amount::decimal as monto,
        tender_value_amount_PEN::decimal as monto_soles,
    from main
    where
        fecha >= '2024-01-01' and
        (moneda = 'USD' or moneda = 'EUR') 
)
select distinct
    count() as cantidad, 
    round(monto_soles / monto, 3) as tasa_imp
from procesos as p
where
    moneda = 'USD' and
    monto != 0 and
    monto_soles != 0
group by tasa_imp
order by cantidad desc;

