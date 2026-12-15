
/*  1/7/2023
1. Realizar una consulta SQL que muestre aquellos clientes que en 2
años consecutivos compraron.
De estos clientes mostrar
	-El código de cliente.
	-El nombre del cliente.
	-El numero de rubros que compro el cliente.
	-La cantidad de productos con composición que compro el cliente en el 2012.

█El resultado deberá ser ordenado por cantidad de facturas del cliente en toda la historia, de manera ascendente.
*/

select
	f.fact_cliente,
	c.clie_razon_social,
	COUNT(distinct p.prod_rubro) as rubros,
	isnull((select SUM(i1.item_cantidad) from Item_Factura i1
			join Factura f1 on i1.item_numero = f1.fact_numero and i1.item_tipo = f1.fact_tipo and i1.item_sucursal = f1.fact_sucursal
			join Composicion c1 on c1.comp_producto = i1.item_producto
			where f1.fact_cliente = f.fact_cliente and YEAR(f1.fact_fecha) = 2012),0) cant_prod_comp_2012
	from Factura f
join Cliente c on c.clie_codigo = f.fact_cliente
join Item_Factura i on i.item_numero = f.fact_numero and i.item_tipo = f.fact_tipo and i.item_sucursal = f.fact_sucursal
join Producto p on p.prod_codigo = i.item_producto
	
where (select COUNT(*) from Factura f1 where f1.fact_cliente = f.fact_cliente and year(f1.fact_fecha) = year(f.fact_fecha)) > 0 
		and (select COUNT(*) from Factura f2 where f2.fact_cliente = f.fact_cliente and year(f2.fact_fecha) = year(f.fact_fecha) + 1) > 0 

group by f.fact_cliente, c.clie_razon_social
order by count(distinct f.fact_tipo+f.fact_sucursal+f.fact_numero) asc



--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

/* MODELO PARCIAL 25/6/2024 (mañana)

Dada la crisis que atraviesa la empresa, el directorio solicita un informe especial para poder analizar y definir la nueva estrategia a adoptar.
Este informe consta de un listado de aquellos productos cuyas ventas de lo que va del año 2012 fueron superiores al 15% del promedio de ventas de los productos vendidos entre los años 2010 y 2011.
En base a lo solicitado, armar una consulta SQL que retorne la siguiente información:
	1. Detalle del producto
	2. Mostrar la leyenda "Popular" si dicho producto figura en más de 100 facturas realizadas en el 2012. Caso contrario, mostrar la leyenda "Sin interés".
	3. Cantidad de facturas en las que aparece el producto en el año 2012.
	4. Código del cliente que más compró dicho producto en el 2012. (en caso de existir más de un cliente, mostrar solamente el de menor código)

NOTA: No se permite el uso de sub-selects en el FROM ni funciones definidas por el usuario para este punto.
*/

select
	prod_detalle as 'Detalle del producto',
	(case when COUNT(distinct fact_numero+fact_sucursal+fact_tipo) > 100 then 'Popular' else 'Sin interes' end) as 'Popularidad',
	count(distinct fact_tipo+fact_sucursal+fact_numero) as 'Cantidad facturas en las que aparece en el 2012',
	(select top 1 f.fact_cliente
		from Item_Factura i
		join Factura f on f.fact_numero = i.item_numero and f.fact_sucursal = i.item_sucursal and f.fact_tipo = i.item_tipo
		where year(f.fact_fecha) = 2012 and i.item_producto = prod_codigo
		group by f.fact_cliente, i.item_producto
		order by sum(i.item_cantidad) desc, f.fact_cliente asc)  as 'Cliente que mas compro el producto en 2012'
from Producto
join Item_Factura on item_producto = prod_codigo
join Factura on fact_numero = item_numero and fact_sucursal = item_sucursal and fact_tipo = item_tipo
where year(fact_fecha) = 2012
group by prod_codigo, prod_detalle
having sum(item_cantidad*item_precio) > 0.15 * (select AVG(i2.item_cantidad*i2.item_precio)
									from Factura f2
									join Item_Factura i2 on i2.item_numero = f2.fact_numero and i2.item_tipo = f2.fact_tipo and i2.item_sucursal = f2.fact_sucursal
									where (YEAR(fact_fecha) = 2010 or YEAR(fact_fecha) = 2011)) 
order by prod_detalle


------------------------------------------------------------------------------------------------------------------------------------------------------------------------

/* 4/7/2023
1. Se solicita estadística por Año y familia, para ello se deberá mostrar.
Año, Código de familia, Detalle de familia, cantidad de facturas, cantidad
de productos con COmposición vendidOs, monto total vendido.
 
Solo se deberán considerar las familias que tengan al menos un producto con
composición y que se hayan vendido conjuntamente (en la misma factura)
con otra familia distinta.
*/


select
    year(fact_fecha) as 'Año',
    fa.fami_id as 'Código de familia',
    fa.fami_detalle as 'Detalle de familia',
    count(distinct f.fact_numero+f.fact_sucursal+f.fact_tipo) as 'Cantidad de facturas',
    count(distinct case when c.comp_producto is not null then i.item_producto end) as 'Cantidad de productos con composición vendidos',
    sum(i.item_cantidad * i.item_precio) as 'Monto total vendido'
from Factura f
join Item_Factura i on f.fact_numero = i.item_numero and f.fact_sucursal = i.item_sucursal and f.fact_tipo = i.item_tipo
join Producto p on i.item_producto = p.prod_codigo
join Familia fa on p.prod_familia = fa.fami_id
left join Composicion c on p.prod_codigo = c.comp_producto
where exists (select 1 from Composicion c1
                join Producto p1 on c1.comp_producto = p1.prod_codigo
                join Item_Factura i1 on p1.prod_codigo = i1.item_producto
                join Factura f1 on i1.item_numero = f1.fact_numero and i1.item_tipo = f1.fact_tipo and i1.item_sucursal = f1.fact_sucursal
                where f1.fact_numero = f.fact_numero and f1.fact_sucursal = f.fact_sucursal and f1.fact_tipo = f.fact_tipo
                and c1.comp_producto <> c.comp_producto)
group by year(fact_fecha), fa.fami_id, fa.fami_detalle
order by year(fact_fecha), fa.fami_id, fa.fami_detalle


-----------------------------------------------------------------------------------------------------------

/*
    Listado con los 5 productos mas vendidos y los 5 productos menos vendidos durante el 2012.
    Comparar la cantidad vendida de los productos en el 2012 con la cantidad vendida en el 2011
    e indicar "Mas ventas" o "Menos ventas" segun corresponda.
    Indicar el detalle del envase. 
    Si un producto no tuvo ventas ene el año se debe considerar como producto menos vendido y mostrarlos 
    en orden alfabetico en caso de empate
*/

select
	prod_codigo as 'Producto', 
	case 
		when isnull(sum(item_cantidad), 0) > (
			select isnull(sum(item_cantidad), 0)
			from Factura
			join Item_Factura on fact_tipo+fact_sucursal+fact_numero = item_tipo+item_sucursal+item_numero
			where item_producto = prod_codigo and year(fact_fecha) = 2011
		) then 'Más ventas'
		else 'Menos ventas'
	end as 'Comparación año anterior',
	enva_detalle as 'Detalle de Envase'
from 
	Factura
	join Item_Factura on fact_tipo+fact_sucursal+fact_numero = item_tipo+item_sucursal+item_numero
	right join Producto on item_producto = prod_codigo
	join Envases on prod_envase = enva_codigo
where (
		--top 5 más vendidos
		prod_codigo in (
			select top 5 item_producto
			from 
				Factura
				join Item_Factura on fact_tipo+fact_sucursal+fact_numero = item_tipo+item_sucursal+item_numero
			where year(fact_fecha) = 2012
			group by item_producto
			order by sum(item_cantidad) desc
		)
		--top 5 menos vendidos
		or prod_codigo in (
			select top 5 prod_codigo
			from 
				Factura
				join Item_Factura on fact_tipo+fact_sucursal+fact_numero = item_tipo+item_sucursal+item_numero
				right join Producto on prod_codigo = item_producto
			where (year(fact_fecha) = 2012 or fact_fecha is null)
			group by 
				prod_codigo,
				prod_detalle
			order by isnull(sum(item_cantidad), 0) asc, prod_detalle asc
		)
	) and (year(fact_fecha) = 2012 or fact_fecha is null)
group by
	prod_codigo,
	prod_envase,
	enva_detalle
order by isnull(sum(item_cantidad), 0) desc

------------------------------------------------------------------------------------------------------------------------------------------------------------------------

/*
PARCIAL SQL 25/06 TN
	En pos de la mejora continua y poder optimizar el uso de los depositos, se pide un infrome con esta informacion:
	-El deposito
	-El domicilio del deposito
	-Cantidad de productos compuestos con stock
	-Cantidad de productos no compuestos con stock
	-Indicar "Mayoria compuestos" en caso de que el deposito tenga mayor cantidad de productos compuestos 
	o "Mayoria no compuestos" en caso contrario
	-Empleado mas joven de todos los depositos

	Solamente mostrar aquellos depositos en donde la cantidad total de porductos en stock es entre 0 y 1000
*/

select  
    d.depo_codigo as 'Deposito',
    d.depo_domicilio as 'Domicilio',
    (
		select count(distinct stoc_producto) 
		from STOCK
		where stoc_deposito = d.depo_codigo and stoc_producto in (select comp_producto from Composicion)and stoc_cantidad > 0
	) as 'Cantidad de productos compuestos con stock',
    (
		select count(distinct stoc_producto)
		 from STOCK
		 where stoc_deposito = d.depo_codigo and stoc_producto not in (select comp_producto from Composicion) and stoc_cantidad > 0
	) as 'Cantidad de productos no compuestos con stock',
    (case when
        (select count(distinct stoc_producto) 
		from STOCK
		where stoc_deposito = d.depo_codigo and stoc_producto in (select comp_producto from Composicion)and stoc_cantidad > 0)
		>
        (select count(distinct stoc_producto)
			from STOCK
			where stoc_deposito = d.depo_codigo and stoc_producto not in (select comp_producto from Composicion) and stoc_cantidad > 0)
	then 'Mayoría compuestos' 
	else 'Mayoría no compuestos' end) as 'Mayoría de productos',
    (select top 1 empl_codigo 
     from Empleado 
     join DEPOSITO on empl_codigo = depo_encargado
     order by empl_nacimiento desc) as 'Empleado mas joven'
from DEPOSITO d
join STOCK s on d.depo_codigo = s.stoc_deposito
group by d.depo_codigo, d.depo_domicilio
having count(distinct stoc_producto) between 0 and 1000

------------------------------------------------------------------------------------------------------------------------------------------------------------------------

/*
PARCIAL SQL 25/06 TM
	Si un producto no es vendido en un deposito determinado entonces no posee registros de el.
	Consulta para que todos los productos que se quedaron sin stock en un deposito (0 o null)
	y poseen un stock mayor al punto de reposicion en otro deposito, devuelva:
		- Codigo del producto
		- Detalle del producto
		- Domicilio del deposito sin stock
		- Cantidad de depositos con un stock superior al punto de reposicion
	Ordenar la consulta por codigo del producto
*/
SELECT 
    s1.stoc_producto AS 'Código de producto',
    p.prod_detalle AS 'Detalle del producto',
    d1.depo_domicilio AS 'Domicilio del depósito sin stock',
    (
        SELECT COUNT(DISTINCT s2.stoc_deposito)
        FROM STOCK s2
        WHERE s2.stoc_producto = s1.stoc_producto
        AND s2.stoc_cantidad > s2.stoc_punto_reposicion
    ) AS 'Cantidad de depósitos con un stock superior al punto de reposición'
FROM STOCK s1
JOIN Producto p ON s1.stoc_producto = p.prod_codigo
JOIN DEPOSITO d1 ON s1.stoc_deposito = d1.depo_codigo
WHERE (s1.stoc_cantidad = 0 OR s1.stoc_cantidad IS NULL)
AND EXISTS (
    SELECT 1
    FROM STOCK s3
    WHERE s3.stoc_producto = s1.stoc_producto
    AND s3.stoc_deposito != s1.stoc_deposito
    AND s3.stoc_cantidad > s3.stoc_punto_reposicion
)
ORDER BY s1.stoc_producto;


------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--VERRRRRRRRRR
/*
	Realizar una consulta que permita saber los clientes que compraron en 2012 un producto de todos los rubros disponibles 
	Mostrar:
		- Codigo del cliente
		- Codigo y nombre del producto que mas cantidad compro
		- Cantidad de productos distintos comprados por el cliente
		- Cantidad de productos con composicion comprados por el cliente
	El resultado debe ser ordenado por razon social del cliente asc, luego por los clientes que compraron entre un 20% y 30% 
	del total facturado en 2012 y luego los restantes
*/

select 
	clie_codigo as 'Codigo del cliente',
	(select top 1 prod_codigo 
		from Producto 
		join Item_Factura on item_producto = prod_codigo 
		join Factura on fact_tipo = item_tipo and fact_sucursal = item_sucursal and fact_numero = item_numero
		where fact_cliente = clie_codigo and year(fact_fecha) = 2012
		group by prod_codigo
		order by sum(item_cantidad) desc) as 'Codigo del producto mas comprado',
	(select top 1 prod_detalle 
		from Producto 
		join Item_Factura on item_producto = prod_codigo 
		join Factura on fact_tipo = item_tipo and fact_sucursal = item_sucursal and fact_numero = item_numero
		where fact_cliente = clie_codigo and year(fact_fecha) = 2012
		group by prod_codigo, prod_detalle
		order by sum(item_cantidad) desc) as 'Detalle del producto mas comprado',
	count(distinct i.item_producto) as 'Porductos distintos comprados',
	count(distinct case when comp_componente is not null then i.item_producto end) as 'Cantidad productos con composicion'
from Cliente
join Factura f on f.fact_cliente = clie_codigo
join Item_Factura i on f.fact_tipo = i.item_tipo and f.fact_sucursal = i.item_sucursal and f.fact_numero = i.item_numero
join Producto p on p.prod_codigo = i.item_producto
left join Composicion on comp_producto = p.prod_codigo
left join Rubro r on p.prod_rubro = r.rubr_detalle
where year(fact_fecha) = 2012 
AND clie_codigo IN (
      SELECT fact_cliente
      FROM Factura
      JOIN Item_Factura ON fact_tipo = item_tipo AND fact_sucursal = item_sucursal AND fact_numero = item_numero
      JOIN Producto ON prod_codigo = item_producto
      WHERE YEAR(fact_fecha) = 2012
      GROUP BY fact_cliente
      HAVING COUNT(DISTINCT prod_rubro) = (SELECT COUNT(DISTINCT rubr_id) FROM Rubro)
  )
group by clie_codigo , clie_razon_social
order by clie_razon_social asc

------------------------------------------------------------------------------------------------------------------------------------------------------------------------

/*
	PARCIAL SQL
	Realizar una consulta que para todas las zonas que tengan 3 o más depositos devuelva:
		- Detalle zona
		- Cantidad de depositos por zona
		- Cantidad de productos distintos compuestos en sus depositos
		- Producto mas vendido en el año 2012 que tenga stock en alguno de los depositos de la zona
		- Encargado que mas vendio en la historia de la zona

	El resultado debera ser ordenado por monto total vendido del encargado de manera descendiente
*/

select 
	zona_detalle as 'Zona deposito',
	count(distinct depo_codigo) as 'Cantidad depositos en la zona',
	(select count(distinct comp_producto)
		from Composicion
		join STOCK s1 on s1.stoc_producto = comp_producto
		join DEPOSITO d1 on d1.depo_codigo = s1.stoc_deposito
		where d1.depo_zona = zona_codigo
	) as 'Cantidad de productos compuestos',
	(select top 1 item_producto 
		from Item_Factura 
		join STOCK s on s.stoc_producto = item_producto 
		join DEPOSITO d on s.stoc_deposito = d.depo_codigo
		join Factura on fact_numero= item_numero and fact_sucursal = item_sucursal and fact_tipo = item_tipo
		where d.depo_zona = zona_codigo and year(fact_fecha)=2012
		group by item_producto
		having sum(s.stoc_cantidad) > 0
		order by sum(item_cantidad) desc) as 'Producto mas vendido en 2012 con stock en la zona',
	(select top 1 f2.fact_vendedor 
		from Factura f2 
		join DEPOSITO d2 on depo_encargado = fact_vendedor
		where d2.depo_zona = zona_codigo 
		group by f2.fact_vendedor 
		order by sum(f2.fact_total) desc) as 'Encargado que mas vendio'
from Zona
join DEPOSITO on depo_zona = zona_codigo
group by zona_codigo, zona_detalle
having count(distinct depo_codigo) >= 3 
order by (select sum(f.fact_total) 
	from Factura f 
	join DEPOSITO d3 on d3.depo_encargado = fact_vendedor 
	where d3.depo_zona = zona_codigo) desc

------------------------------------------------------------------------------------------------------------------------------------------------------------------------

/*
	PARCIAL SQL
	Realizar una consulta que retorne para los 10 clientes que mas compraron en 2012 y que fueron atendidios por 3 vendedores distintos:
		- Apellido y nombre del cliente
		- Cantidad de productos comprados en 2012
		- Cantidad de unidades compradas dentro del primer semestre del 2012

	El resultado debera estar ordenado por la cantidad de ventas del 2012 de cada cliente de manera descendiente.
	Ante igualdad de ventasm ordenar por codigo de cliente
*/

select top 10 
	clie_razon_social as 'Apellido y nombre del cliente',
	count(item_producto) as 'Cantidad productos comprados en 2012',
	(select sum(i.item_cantidad) 
		from Item_Factura i 
		join Factura f ON  f.fact_numero = i.item_numero and f.fact_sucursal = i.item_sucursal and f.fact_tipo = i.item_tipo
		where fact_cliente = clie_codigo 
		and year(f.fact_fecha)=2012 
		and month(f.fact_fecha) <= 6) as 'Unidades compradas en el primer semestre del 2012' 
from Cliente
join Factura on clie_codigo = fact_cliente
join Item_Factura on fact_numero = item_numero and fact_sucursal = item_sucursal and fact_tipo = item_tipo
where year(fact_fecha) = 2012
group by clie_codigo, clie_razon_social
having count(distinct fact_vendedor) >= 1
order by count(distinct fact_numero+fact_sucursal+fact_tipo) desc, clie_codigo 

/*
	PARCIAL SQL
	Escriba una consulta sql que retorne una estadística basada en la facturacion por año y
	envase devolviendo las siguientes columnas:
		- Año
		- Codigo de envase
		- Detalle del envase
		- Cantidad de productos que tienen ese envase
		- Cantidad de productos facturados de ese envase
		- Producto mas vendido de ese envase
		- Monto total de venta de ese envase en ese año
		- Porcentaje de la venta de ese envase respecto al total vendido de ese año
	Los datos deberan ser ordenados por año y dentro del año por el envase con más
	facturación de mayor a menor
*/

select 
    year(f.fact_fecha) as 'Año',
    e.enva_codigo as 'Codigo de envase',
    e.enva_detalle as 'Detalle del envase',
    count(distinct p.prod_codigo) as 'Cantidad de productos con ese envase',
    sum(i.item_cantidad) as 'Cantidad de productos facturados con ese envase',
    (select top 1 prod_codigo 
        from Producto 
        join Item_Factura on prod_codigo = item_producto 
        join Factura on item_numero = fact_numero and item_sucursal = fact_sucursal and item_tipo = fact_tipo
        where prod_envase = e.enva_codigo and year(fact_fecha) = year(f.fact_fecha)
        group by prod_codigo
        order by sum(item_cantidad) desc) as 'Producto mas vendido',
    sum(i.item_cantidad * i.item_precio) as 'Monto total de venta',
    sum(i.item_cantidad * i.item_precio) / (select sum(item_cantidad * item_precio) 
                                        from Item_Factura 
                                        join Factura on item_numero = fact_numero and item_sucursal = fact_sucursal and item_tipo = fact_tipo
                                        where year(fact_fecha) = year(f.fact_fecha)) * 100 as 'Porcentaje de la venta respecto al total'
from Factura f
join Item_Factura i on f.fact_numero = i.item_numero and f.fact_sucursal = i.item_sucursal and f.fact_tipo = i.item_tipo
join Producto p on i.item_producto = p.prod_codigo
left join Envases e on p.prod_envase = e.enva_codigo
group by year(f.fact_fecha), e.enva_codigo, e.enva_detalle
order by year(f.fact_fecha), sum(i.item_cantidad * i.item_precio) desc


------------------------------------------------------------------------------------------------------------------------------------------------------------------------

/*
	PARCIAL SQL
	Escriba una consulta sql que retorne una estadistica de venta para todos los rubros por
	trimestre contabilizando todos los años. Se mostraran como maximo 4 filas por rubro (1
	por cada trimestre).
	Se deben mostrar 4 columnas:
		- Detalle del rubro
		- Numero de trimestre del año (1 a 4)
		- Cantidad de facturas emitidas en el trimestre en las que se haya vendido al
		menos un producto del rubro
		- Cantidad de productos diferentes del rubro vendidos en el trimestre
	El resultado debe ser ordenado alfabeticamente por el detalle del rubro y dentro de cada
	rubro primero el trimestre en el que mas facturas se emitieron.
	No se deberan mostrar aquellos rubros y trimestres para los cuales las facturas emitiadas
	no superen las 100.
	En ningun momento se tendran en cuenta los productos compuestos para esta
	estadistica.
	*/

select 
    rubr_detalle,
    case when month(fact_fecha) between 1 and 4 then 1
        when month(fact_fecha) between 5 and 8 then 2
        when month(fact_fecha) between 9 and 12 then 3
    end as 'Trimestre',
    count(distinct fact_numero+fact_sucursal+fact_tipo) as 'Cantidad de facturas emitidas',
    count(distinct item_producto) as 'Cantidad de productos diferentes vendidos'
from Rubro
join Producto on prod_rubro = rubr_id
join Item_Factura on prod_codigo = item_producto
join Factura on item_numero = fact_numero and item_sucursal = fact_sucursal and item_tipo = fact_tipo
group by rubr_detalle, case when month(fact_fecha) between 1 and 4 then 1
        when month(fact_fecha) between 5 and 8 then 2
        when month(fact_fecha) between 9 and 12 then 3
    end
having count(distinct fact_numero+fact_sucursal+fact_tipo) > 100
order by rubr_detalle, count(distinct fact_numero+fact_sucursal+fact_tipo) desc

------------------------------------------------------------------------------------------------------------------------------------------------------------------------
