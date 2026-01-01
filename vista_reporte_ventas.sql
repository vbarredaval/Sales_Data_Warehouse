/*
 vista: reporte mensual de ventas
 integración: dashboard desktop (electron)
 victor barreda
*/

create or replace view vw_reporte_ventas_kpi as

with ventas_mensuales as (
    select 
        v.id_tienda,
        -- agrupar por inicio de mes
        date_trunc('month', v.fecha_venta) as mes,
        sum(v.total_venta) as ingreso_total,
        count(v.id_ticket) as total_trx
    from ventas_historico v
    where v.estado = 'FINALIZADO'
    group by 1, 2
)
select 
    t.nombre_tienda,
    vm.mes,
    vm.ingreso_total,
    
    -- ticket promedio (control de división por cero)
    round(vm.ingreso_total / nullif(vm.total_trx, 0), 2) as ticket_promedio,
    
    -- flag de estado para ui (semáforo)
    case 
        when vm.ingreso_total > 10000 then 'ALTO'
        when vm.ingreso_total > 5000 then 'MEDIO'
        else 'BAJO'
    end as kpi_status
from ventas_mensuales vm
join tiendas t ON vm.id_tienda = t.id_tienda
order by vm.mes desc;
