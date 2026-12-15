--Parciales T-SQL

-- Crear el trigger para verificar los precios y registrar los errores
CREATE TRIGGER trg_verificar_precio_producto
ON Item_Factura
INSTEAD OF INSERT
AS
BEGIN
    DECLARE @item_tipo CHAR(1),
            @item_sucursal CHAR(4),
            @item_numero CHAR(8),
            @item_producto CHAR(8),
            @item_cantidad DECIMAL(12,2),
            @item_precio DECIMAL(12,2),
            @prod_precio DECIMAL(12,2);

    DECLARE c1 CURSOR FOR
        SELECT item_tipo, item_sucursal, item_numero, item_producto, item_cantidad, item_precio
        FROM inserted;

    OPEN c1;
    FETCH NEXT FROM c1 INTO @item_tipo, @item_sucursal, @item_numero, @item_producto, @item_cantidad, @item_precio;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- Obtener el precio del producto desde la tabla Producto
        SELECT @prod_precio = prod_precio
        FROM Producto
        WHERE prod_codigo = @item_producto;

        -- Comparar el precio del item con el precio del producto
        IF (@item_precio <> @prod_precio)
        BEGIN
            -- Registrar el error en la tabla Error_Precio_Item
            INSERT INTO Error_Precio_Item (err_tipo, err_sucursal, err_numero, err_producto, err_cantidad, err_precio_erroneo, err_precio_correcto)
            VALUES (@item_tipo, @item_sucursal, @item_numero, @item_producto, @item_cantidad, @item_precio, @prod_precio);

            -- Insertar el item con el precio correcto en la tabla Item_Factura
            INSERT INTO Item_Factura (item_tipo, item_sucursal, item_numero, item_producto, item_cantidad, item_precio)
            VALUES (@item_tipo, @item_sucursal, @item_numero, @item_producto, @item_cantidad, @prod_precio);
        END
        ELSE
        BEGIN
            -- Insertar el item en la tabla Item_Factura
            INSERT INTO Item_Factura (item_tipo, item_sucursal, item_numero, item_producto, item_cantidad, item_precio)
            VALUES (@item_tipo, @item_sucursal, @item_numero, @item_producto, @item_cantidad, @item_precio);
        END;

        -- Actualizar el total de la factura
        UPDATE Factura
        SET fact_total = (SELECT SUM(i.item_precio * i.item_cantidad)
                          FROM Item_Factura i
                          WHERE i.item_tipo = @item_tipo AND i.item_numero = @item_numero AND i.item_sucursal = @item_sucursal)
        WHERE fact_tipo = @item_tipo AND fact_numero = @item_numero AND fact_sucursal = @item_sucursal;

        FETCH NEXT FROM c1 INTO @item_tipo, @item_sucursal, @item_numero, @item_producto, @item_cantidad, @item_precio;
    END;

    CLOSE c1;
    DEALLOCATE c1;
END;


--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

/* MODELO PARCIAL 25/6/2024 mañana

Realizar el o los objetos de base de datos necesarios para que dado un código de producto y una fecha, devuelva la mayor cantidad de días consecutivos a partir de esa fecha que el producto tuvo al
menos la venta de una unidad en el día, el sistema de ventas on line está habilitado 24-7, por lo que se deben evaluar todos los días incluyendo domingos y feriados.

*/

go
alter function dias_consecutivos(@codigo_producto char(8), @fecha date)
returns integer
as
begin
	declare @max_dias_consecutivos integer, @dia_siguiente date
	set @max_dias_consecutivos = 0
	set @dia_siguiente = (select top 1 fact_fecha 
						from Factura 
						join Item_Factura on fact_tipo = item_tipo and fact_sucursal = item_sucursal and fact_numero = item_numero
						where item_producto = @codigo_producto and fact_fecha = @fecha + 1)
	if @dia_siguiente is null
		return @max_dias_consecutivos
	set @max_dias_consecutivos = 1 + dbo.dias_consecutivos(@codigo_producto, @dia_siguiente)
	return @max_dias_consecutivos 
end


----------------------------------------------------------------------------

/*
	La compañia desea implementar una politica para incrementar el consumo de productos. Se pide crear el/los
	objetos necesarios para que se imprima un cupon con la leyenda "Ud. accedera a un 5% de descuento en su proxima factura"
	a los clientes que realicen compras superiores a los 5000 y que entre los productos comprados haya alguno de los 
	rubros:
	- pilas
	- pastillas
	- articulos de tocador 
*/
go
create trigger imprimir_cupon_descuento
on Item_Factura for insert
as
begin
    declare @cliente char(6)
    declare c1 cursor for
        (select distinct fact_cliente from inserted i
            join Factura f on f.fact_numero+f.fact_sucursal+f.fact_tipo=i.item_numero+i.item_sucursal+i.item_tipo
            join Producto p on p.prod_codigo = i.item_producto
            join Rubro r on r.rubr_id = p.prod_rubro
            where f.fact_total > 5000 and (r.rubr_detalle = 'PILAS' or r.rubr_detalle = 'PASTILLAS' or r.rubr_detalle = 'ARTICULOS DE TOCADOR'))
    open c1
    fetch next from c1 into @cliente
    while @@FETCH_STATUS = 0
    begin
        print @cliente + ': Ud. accedera a un 5% de descuento en su proxima factura'
        fetch next from c1 into @cliente
    end
    close c1
    deallocate c1
end

/*
TSQL
Dado el contexto inflacionario se tiene que aplicar un control en el cual nunca se permita vender un producto a un precio
que no esté entre 0%-5% del precio de venta del producto el mes anterior, ni tampoco que esté en más de un 50% el precio del
mismo producto que hace 12 meses atrás. Aquellos productos nuevos, o que no tuvieron ventas en meses anteriores no debe 
considerar esta regla ya que no hay precio de referencia. */
go
create trigger control_inflacion on Item_Factura
for insert
as begin
    declare @prod char(6), @fecha smalldatetime, @precio decimal(12,2), 
    @sucursal char(4), @num char(8), @tipo char(1)
    declare c1 cursor for
    select fact_numero, fact_sucursal, fact_tipo from inserted 
    join Factura on fact_numero+fact_sucursal+fact_tipo = item_numero+item_sucursal+item_tipo

    open c1
    fetch next from c1 into  @num, @sucursal ,@tipo

    while @@fetch_status = 0
    begin

        declare c2 cursor for 
        select item_producto, fact_fecha, item_precio from inserted
        join Factura on fact_numero+fact_sucursal+fact_tipo = item_numero+item_sucursal+item_tipo
        where fact_numero+fact_sucursal+fact_tipo = @num + @sucursal + @tipo

        open c2
        fetch next from c2 into @prod, @fecha, @precio

        while @@fetch_status = 0
        begin

            if exists(select 1 from Item_Factura where item_producto = @prod 
            and item_numero+item_sucursal+item_tipo <> @num+@sucursal+@tipo)
            begin 
                if exists(select 1 from Item_Factura 
                join Factura on fact_numero+fact_sucursal+fact_tipo = item_numero+item_sucursal+item_tipo
                where item_producto = @prod and datediff(month, @fecha, fact_fecha) = 1 and @precio > item_precio * 1.05)
                begin 
                    delete from Item_Factura
                    where item_numero = @num and item_sucursal = @sucursal and item_tipo = @tipo

                    delete from Factura
                    where fact_numero = @num and fact_sucursal = @sucursal and fact_tipo = @tipo

                    close c2
                    deallocate c2
                end

                if exists(select 1 from Item_Factura 
                join Factura on fact_numero+fact_sucursal+fact_tipo = item_numero+item_sucursal+item_tipo
                where item_producto = @prod and datediff(year, @fecha, fact_fecha) = 1 and @precio > item_precio * 1.5)
                begin 
                    delete from Item_Factura
                    where item_numero = @num and item_sucursal = @sucursal and item_tipo = @tipo

                    delete from Factura
                    where fact_numero = @num and fact_sucursal = @sucursal and fact_tipo = @tipo

                    close c2
                    deallocate c2
                end
            end

            fetch next from c2 into @prod, @fecha, @precio
        end
        
        fetch next from c1 into @prod, @fecha, @precio, @num, @sucursal ,@tipo   
    end

    close c1
    deallocate c1
end


/*
    Se pide crear el/los objetos necesarios para que se imprima un cupon con la leyenda 
    "Recuerde solicitar su regalo sorpresa en su proxima compra" a los clientes que:
    entre los productos comprados hayan adquirido algun producto de los rubros "PILAS" o "PASTILLAS"
    y que tengan un limite crediticio menor a 15000

*/

go
create trigger imprimir_cupon_regalo
on Item_Factura for insert
as
begin
	declare @cliente char(6)
	declare c1 cursor for
		(select distinct fact_cliente from inserted i
			join Factura f on i.item_numero+i.item_sucursal+i.item_tipo=f.fact_numero+f.fact_sucursal+f.fact_tipo
			join Producto p on p.prod_codigo = i.item_producto
			join Rubro r on r.rubr_id = p.prod_rubro
			join Cliente c on c.clie_codigo = fact_cliente
			where c.clie_limite_credito < 15000 and (r.rubr_detalle = 'PILAS' or r.rubr_detalle = 'PASTILLAS'))
	open c1
	fetch next from c1 into @cliente
	while @@fetch_status = 0
	begin
		print @cliente + ': Recuerde solicitar su regalo sorpresa en su proxima compra'
		fetch next from c1 into @cliente
	end
	close c1
	deallocate c1
end



/*
PARCIAL T-SQL 25/06 TN
 La compañia desea implementar una politica para incrementar el consumo de productos. Se pide crear el/los
	objetos necesarios para que se imprima un cupon con la leyenda "Ud. accedera a un 5% de descuento en su proxima factura"
	a los clientes que realicen compras superiores a los 5000 y que entre los productos comprados haya alguno de los 
	rubros:
	- PILAS
	- PASTILLAS
	- ARTICULOS DE TOCADOR
*/

create trigger imprimir_cupon_descuento
on Factura
after insert
as
begin
    declare @cliente char(6)
    declare c1 cursor for
        (select distinct fact_cliente from inserted i
            join Item_Factura f on i.fact_numero+i.fact_sucursal+i.fact_tipo=f.item_numero+f.item_sucursal+f.item_tipo
            join Producto p on p.prod_codigo = f.item_producto
            join Rubro r on r.rubr_id = p.prod_rubro
            where fact_total > 5000 and (r.rubr_detalle = 'PILAS' or r.rubr_detalle = 'PASTILLAS' or r.rubr_detalle = 'ARTICULOS DE TOCADOR'))
    open c1
    fetch next from c1 into @cliente
    while @@FETCH_STATUS = 0
    begin
        print @cliente + ': Ud. accedera a un 5% de descuento en su proxima factura'
        fetch next from c1 into @cliente
    end
    close c1
    deallocate c1
end



/*
	PARCIAL T-SQL
	El campo fact_vendedor representa al empleado que vendio la factura. implementar el/los objetos necesarios para 
	respetar la integridad referencial de dicho campo suponiendo que no existe una foreign key entre ambos
	No se puede usar una foreign key para el ejercicio, buscar otro metodo
*/

go
create trigger trg_factura_before_insert_update
on Factura
instead of insert, update
as
begin
    if exists (
        select 1
        from inserted i
        left join Empleado e on i.fact_vendedor = e.empl_codigo
        where e.empl_codigo is null
    )
    begin
        print('El vendedor no existe en la tabla Empleado.');
        rollback transaction;
    end
    else
    begin
        -- Si es una operación de inserción
        insert into Factura (fact_tipo, fact_sucursal, fact_numero, fact_fecha, fact_vendedor, fact_total)
        select fact_tipo, fact_sucursal, fact_numero, fact_fecha, fact_vendedor, fact_total
        from inserted;
        
        -- Si es una operación de actualización
        update Factura
        set fact_tipo = i.fact_tipo,
            fact_sucursal = i.fact_sucursal,
            fact_numero = i.fact_numero,
            fact_fecha = i.fact_fecha,
            fact_vendedor = i.fact_vendedor,
            fact_total = i.fact_total
        from Factura f
        join inserted i on f.fact_tipo = i.fact_tipo and f.fact_sucursal = i.fact_sucursal and f.fact_numero = i.fact_numero;
    end
end;


/* 19/11/2022
1. Implementar una regla de negocio en línea donde nunca una factura
nueva tenga un precio de producto distinto al que figura en la tabla
PRODUCTO. Registrar en una estructura adicional todos los casos
donde se intenta guardar un precio distinto.
*/

-- Crear la tabla para registrar los errores de precios
CREATE TABLE Error_Precio_Item (
    err_tipo CHAR(1),
    err_sucursal CHAR(4),
    err_numero CHAR(8),
    err_producto CHAR(8),
    err_cantidad DECIMAL(12,2),
    err_precio_erroneo DECIMAL(12,2),
    err_precio_correcto DECIMAL(12,2),
    PRIMARY KEY (err_tipo, err_sucursal, err_numero, err_producto),
    FOREIGN KEY (err_tipo, err_sucursal, err_numero) REFERENCES Factura(fact_tipo, fact_sucursal, fact_numero),
    FOREIGN KEY (err_producto) REFERENCES Producto(prod_codigo)
);
GO


/* 1/7/2023

2. Implementar una regla de negocio para mantener siempre consistente
(actualizada bajo cualquier circunstancia) INSERT UPDATE DELETE

una nueva tabla llamada PRODUCTOS_VENDIDOS. 
En esta tabla debe registrar el periodo (YYYYMM),
 el código de producto,
  el precio máximo de venta 
  y las unidades vendidas. 
  
  Toda esta información debe estar por periodo (YYYYMM).*/

create table PRODUCTOS_VENDIDOS (
		prodv_periodo char(6), 
		prodv_producto char(8), 
		prodv_precio_max decimal(12,2), 
		prodv_unidades decimal(12,2) 
)
GO


create procedure completar_productos_vendidos
as
begin
	insert into PRODUCTOS_VENDIDOS
	select CONCAT(YEAR(fact_fecha),MONTH(fact_fecha)), item_producto, MAX(item_precio), SUM(item_cantidad) from Item_Factura
			join Factura on fact_tipo = item_tipo and fact_numero = item_numero and fact_sucursal = item_sucursal
	group by CONCAT(YEAR(fact_fecha),MONTH(fact_fecha)), item_producto
	order by CONCAT(YEAR(fact_fecha),MONTH(fact_fecha)), item_producto
end
go


create trigger parcial_1_7_2023 on Item_Factura after insert, update
as
begin
	declare @periodo char(6), @producto char(8), @precio_max decimal(12,2), @unidades decimal(12,2)
	declare c1 cursor for (select CONCAT(YEAR(fact_fecha),MONTH(fact_fecha)), item_producto, MAX(item_precio), SUM(item_cantidad) from inserted
								join Factura on fact_tipo = item_tipo and fact_numero = item_numero and fact_sucursal = item_sucursal
								group by CONCAT(YEAR(fact_fecha),MONTH(fact_fecha)), item_producto)
	open c1
	fetch next from c1 into @periodo, @producto, @precio_max, @unidades
	while @@FETCH_STATUS = 0
		begin
			if not exists (select 1 from PRODUCTOS_VENDIDOS where prodv_periodo = @periodo and prodv_producto = @producto)
				begin
					insert into PRODUCTOS_VENDIDOS(prodv_periodo, prodv_producto, prodv_precio_max, prodv_unidades)
						values (@periodo, @producto, @precio_max, @unidades)
				end
			else
				begin
					update PRODUCTOS_VENDIDOS set prodv_unidades = prodv_unidades + @unidades, 
												  prodv_precio_max = case when (prodv_precio_max < @precio_max) then @precio_max else prodv_precio_max end
												  where prodv_periodo = @periodo and prodv_producto = @producto
				end
			fetch next from c1 into @periodo, @producto, @precio_max, @unidades
		end
	close c1
	deallocate c1
end
go

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

/* 8/7/2023

2. Por un error de programación la tabla item factura le ejecutaron DROP a la primary key y a sus foreign key.
Este evento permitió la inserción de filas duplicadas (exactas e iguales) y también inconsistencias debido a la falta de FK.
Realizar un algoritmo que resuelva este inconveniente depurando los datos de manera coherente y lógica y que deje la estructura de la tabla item factura de manera correcta.
*/

CREATE TABLE Item_Factura_Nueva (
    item_tipo char(1),
    item_sucursal char(4),
    item_numero char(8),
    item_producto char(8),
    item_cantidad decimal(12,2),
	item_precio decimal(12,2)
);

INSERT INTO Item_Factura_Nueva (item_tipo, item_sucursal, item_numero, item_producto, item_cantidad, item_precio)
SELECT DISTINCT item_tipo, item_sucursal, item_numero, item_producto, item_cantidad, item_precio
FROM Item_Factura;

TRUNCATE TABLE Item_Factura;

INSERT INTO Item_Factura (item_tipo, item_sucursal, item_numero, item_producto, item_cantidad, item_precio)
SELECT item_tipo, item_sucursal, item_numero, item_producto, item_cantidad, item_precio
FROM Item_Factura_Nueva;

ALTER TABLE Item_Factura
ADD FOREIGN KEY (item_tipo, item_sucursal, item_numero) REFERENCES Factura (fact_tipo, fact_sucursal, fact_numero);

ALTER TABLE Item_Factura
ADD FOREIGN KEY (item_producto) REFERENCES Producto (prod_codigo);

DROP TABLE Item_Factura_Nueva;


/* 
	PARCIAL T-SQL
	Agregar una columna a la tabla composicion que indique si un componente puede o no venderse solo (componente que es o no es producto)
	Implementar una regla de negocio para que valide a partir del 1/1/24 que no se pueda ingresar una factura con ventas
	individuales de esos items. Se sabe que lops datos de items solo pueden modificarse la cantidad y NUNCA se puede cambiar
	la fecha de la factura. Existen triggers instead of sobre las tablas de documentos comerciales que no se pueden tocar.
*/

alter table Composicion 
add comp_puede_venderse_solo bit not null default 0;

go
create trigger control_ventas_componentes on Factura after insert, update
as
begin
	if exists (select 1 from inserted 
				join Item_Factura on item_numero = fact_numero and item_tipo = fact_tipo and item_sucursal = fact_sucursal
				join Composicion on comp_producto = item_producto
				where fact_fecha > '2024-01-01' and comp_puede_venderse_solo = 0
				and not exists (select 1 from Composicion comp
								where comp_producto = item_producto and comp_componente <> item_producto))
	begin 
		rollback transaction
		print('No se puede ingresar una factura con ventas individuales de componentes que no son productos')
	end
end
go