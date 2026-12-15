------------------------------------------------------------------------------------------------
-------05/12/2023-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

CREATE TABLE Numeros(
	clave INT PRIMARY KEY,
	valor INT
)

--3 A

CREATE TRIGGER t1 ON Numeros
FOR INSERT
AS
BEGIN
	IF EXISTS (SELECT * FROM Numero WHERE clave = 1) 
		AND
	(SELECT TOP 1 n1.clave + 1
	FROM Numeros AS n1
	LEFT JOIN Numeros AS n2 ON n1.clave + 1 = n2.clave
	WHERE n2.clave = NULL
	ORDER BY n1.clave)
		=
	(SELECT COUNT(*) + 1 FROM Numeros)
	BEGIN
		ROLLBACK
		RAISERROR('Los valores del campo clave deben ser consecutivos desde el 1',16,1)
	END

END

--3 B

CREATE TRIGGER t1 ON Numeros FOR INSERT 
AS
BEGIN
	IF EXISTS (SELECT 1
				FROM Inserted i
				WHERE i.valor IS NOT NULL AND i.valor IN (SELECT n.valor FROM Numeros n)
			   )
	BEGIN
		ROLLBACK
		print('Los datos no nulos del campo valor deben ser únicos')
	END
END

------------------------------------------------------------------------------------------------
-------05/12/2023-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------


CREATE TABLE Juego(
	jugador INT,
	jugada INT,
	carta INT
)


--j1.jugada --j1.jugador --j1.carta

--ordenado por numero de jugadas ASC
--en caso de ser misma jugada --> 
	--el que gano la jugada anterior 
--si ambos obtuvieorn misma carta ordena por numero de jugador jugador

SELECT jugador, MAX(carta)
FROM Juego
GROUP BY jugador 
ORDER BY MAX(carta) DESC, jugador

------------------------------------------------------------------------------------------------
-------27/09/2023-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
 
 CREATE TABLE PARAMETROS(
 clave INT PRIMARY KEY,
 valor VARCHAR(100) NULL)

--3 a

/*
En caso de que el procedure se ejecute de forma concurrente y en el mismo instante el select se ejecute al mismo tiempo en dos sesiones paralelas,
se producira un bloqueo compartido por el intento de lectura.
Cuando se llegue al UPDATE ambos porcesos se bloquearan esperando a que el otro proceso finalice, con lo cual se producira un DEADLOCK,
siendo el motor de la base de datos el que elija que proceso matar, y como consecuencia la cantidad de incrementos producidos no será
la misma que la cantidad de invocaciones al procedure
*/

--3 b

/*
La consulta retorna la segunda clave minima y la segunda clave maxima de la tabla parametros
El maximo y minimo son descartados ya que no existe clave mayor al maximo, y tampoco existe clave menor al minimo
*/


------------------------------------------------------------------------------------------------
-------01/08/2023-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

--3 A

/*
SI SE EJECUTA EN SERIALIZABLE y se ejecutan al mismo instante dos selects, se bloquearian de forma copartida, por lo que 
el update quedaria esperando a que el otro proceso comitte, pero el otro proceso estaria en la misma situacion, por lo que
se produce un deadlock.

En caso de read uncomitted, el stock podria llegar a quedar en negativo.
*/


--3 B

CREATE TABLE Producto(
	id INT PRIMARY KEY IDENTITY,
	descripcion VARCHAR(100) NOT NULL
)

CREATE TABLE Deposito(
	id INT PRIMARY KEY IDENTITY,
	descripcion VARCHAR(100) NOT NULL
)


create table Stock(
	id int primary key identity,
	cantidad int not null,
	id_deposito int,
	id_producto int,
	constraint fk_depo foreign key (id_deposito) references Deposito(id),
	constraint fk_prod foreign key (id_producto) references Producto(id)
)

CREATE PROC p1 
AS 
BEGIN 

	DECLARE @prod DECIMAL(12,2), @depo DECIMAL(12,2), @cant INTEGER
	
	DECLARE C1 CURSOR FOR
	SELECT id_deposito, id_producto, SUM(cantidad) 
	FROM Stock 
	GROUP BY id_deposito, id_producto
	HAVING COUNT(*) > 1

	OPEN C1 
	FETCH NEXT INTO @prod, @depo, @cant

	WHILE @@FETCH_STATUS = 0
	BEGIN
		DELETE FROM Stock WHERE id_deposito = @depo AND id_producto = @prod

		INSERT INTO Stock(cantidad, id_deposito, id_producto)
		VALUES(@cant, @depo, @prod)

		FETCH NEXT INTO @prod, @depo, @cant
	END

	CLOSE C1
	DEALLOCATE C1
END

------------------------------------------------------------------------------------------------
-------22/06/2021-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

CREATE TABLE Factura(
	fact_id BIGINT,
	fact_fecha SMALLDATETIME,
	fact_cliente CHAR(6),
	fact_importe_total DECIMAL(12,2)
)

CREATE TABLE Producto(
	prod_codigo CHAR(10),
	prod_detalle CHAR(150),
	prod_precio DECIMAL(12,2)
)

CREATE TABLE Item_Factura(
	item_fact_id BIGINT,
	item_prod_codigo CHAR(10),
	item_cantidad INTEGER,
	item_precio DECIMAL(12,2)
)

ALTER TABLE Factura ADD CONSTRAINT PK_factura PRIMARY KEY(fact_id);

ALTER TABLE Producto ADD CONSTRAINT PK_producto PRIMARY KEY(prod_codigo);

ALTER TABLE Item_Factura ADD CONSTRAINT PK_fact PRIMARY KEY (item_fact_id);

ALTER TABLE Item_Factura ADD CONSTRAINT PK_fact PRIMARY KEY (item_prod_codigo);

ALTER TABLE Item_factura ADD CONSTRAINT fk_item_prod FOREIGN KEY (item_prod_codigo) REFERENCES Producto.prod_codigo;

ALTER TABLE Item_Factura ADD CONSTRAINT fk_item_fact FOREIGN KEY (item_fact_id) REFERENCES Factura.fact_id;


SELECT prod_codigo,

	RTRIM(LTRIM(CHAR((AVG(I.item_precio) * 100) / prod_precio)))) + '%', 

	(SELECT TOP 1 fact_cliente 
	FROM Factura 
	JOIN Item_Factura ON item_fact_id = fact_id AND item_prod_codigo = prod_codigo
	WHERE YEAR(fact_fecha) = 2019
	GROUP BY fact_cliente
	ORDER BY SUM(item_cantidad)),

	(SELECT TOP 1 fact_fecha
	FROM Factura
	JOIN Item_Factura ON item_fact_id = fact_id AND item_prod_codigo = prod_codigo
	WHERE YEAR(fact_fecha) = 2019
	ORDER BY item_cantidad, fact_id) 

	FROM Factura
	JOIN item_factura AS I ON I.item_fact_id = fact_id
	JOIN Producto ON prod_codigo = I.item_prod_codigo
	WHERE YEAR(fact_fecha) = 2019
	GROUP BY I.item_prod_codigo
	ORDER BY SUM(I.item_cantidad)

------------------------------------------------------------------------------------------------
-------02/08/2021-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

CREATE PROCEDURE estadistica_entrenador(@id_entrenador CHAR(10))
AS 
BEGIN
	DECLARE @cant_dependientes INTEGER, @horas_acum_depen INTEGER

	SET @cant_dependientes = dbo.cant_dependientes(@id_entrenador)
	SET @horas_acum_depen = dbo.horas_acum_depen(@id_entrenador)

	PRINT 'El entrenador ' + @id_entrenador + ' tiene un nivel ' + STR(@cant_dependientes) + ' y sus dependientes acumulan ' + STR(@horas_acum_depen) + ' horas semanales'
END
go

CREATE FUNCTION cantidad_dependientes(@id_entrenador CHAR(10))
RETURNS INTEGER
AS 
BEGIN
	DECLARE @ret INTEGER

	SELECT @ret = COUNT(*) + dbo.cantidad_dependientes(entr_id)
	FROM Entrenador 
	WHERE entrenado_por_id = @id_entrenador

	RETURNS @ret

END

CREATE FUNCTION horas_acum_depen(@id_entrenador CHAR(10))
RETURNS INTEGER
AS 
BEGIN
	DECLARE @ret INTEGER

	SELECT @ret = ISNULL(SUM(enes_hs_semanales),0) + dbo.horas_acum_depen(entr_id)
	FROM Entrenador
	JOIN Entrenador_Especialidad ON enes_entrenador_id = entr_id
	WHERE entrenado_por_id = @id_entrenador

	RETURNS @ret
END

------------------------------------------------------------------------------------------------
-------10/03/2021-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

ALTER TABLE Entrenador ADD CONSTRAINT PK_Entrenador PRIMARY KEY(entr_id)

ALTER TABLE Especialidad ADD CONSTRAINT PK_Especialidad PRIMARY KEY(espe_id)

ALTER TABLE Especialidad ADD CONSTRAINT Unique_espe_detalle UNIQUE(espe_detalle)


CREATE TABLE Atleta(
	id INTEGER NOT NULL,
	Apellido CHAR(50),
	Nombre CHAR(50),
	fecha_nacimiento SMALLDATETIME,
	id_entrenador_asignado INTEGER
)

ALTER TABLE Atleta ADD CONSTRAINT PK_Atleta PRIMARY KEY(id)

ALTER TABLE Atleta ADD CONSTRAINT FK_Atleta_Entrenador FOREIGN KEY(id_entrenador_asignado) REFERENCES Entrenador.entr_id

CREATE TABLE Especialidad_por_Entrenador(
	entrenador_id INTEGER NOT NULL,
	especialidad_id INTEGER NOT NULL
)

--ALTER TABLE Especialidad_por_Entrenador ADD CONSTRAINT PK_Especialidad_por_Entrenador PRIMARY KEY()

--paja terminar

------------------------------------------------------------------------------------------------
-------23/09/2021-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

SELECT E1.entr_apellido, 
		E1.entr_nombre,
		ISNULL(superior.entr_apellido,0), 
		ISNULL(superior.entr_nombre,0),
		COUNT(enes_especialidad_id),
		SUM(enes_hs_semanales),
		(SELECT COUNT(enes_especialidad_id) FROM Entrenador_Especialidad WHERE enes_entrenador_id = superior.entr_id),
		(SELECT ISNULL(SUM(enes_hs_semanales),0) FROM Entrenador_Especialidad WHERE enes_entrenador_id = superior.entr_id)
FROM Entrenador AS E1
LEFT JOIN Entrenador AS superior ON superior.entr_id = E1.entrenado_por_id
LEFT JOIN Entrenador_Especialidad ON enes_entrenador_id = E1.entr_id
GROUP BY E1.entr_apellido, E1.entr_nombre, superior.entr_apellido, superior.entr_nombre

------------------------------------------------------------------------------------------------
-------17/07/2018-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

--3 a  

--C

--3 b

SELECT id_empresa,
	COUNT (DISTINCT A.id_area),
	COUNT (Empl.cuit)
FROM Empresa Empr
JOIN Area A ON A.id_empresa = Empr.id_empresa
LEFT JOIN Empleado Empl ON Empl.id_area = A.id_area AND Empl.id_empresa = Empr.id_empresa
WHERE Empr.id_empresa NOT IN (SELECT DISTINCT Er.id_empresa
							FROM Empresa Er
							JOIN Area A ON A.id_empresa = Er.id_empresa
							LEFT JOIN Empleado El ON El.id_area = A.id_area AND Er.id_empresa = El.id_empresa
							GROUP BY Er.id_empresa, A.id_area
							HAVING COUNT(El.cuit) > 10 
							)
GROUP BY id_empresa


------------------------------------------------------------------------------------------------
-------12/03/2018-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

--3 a

--la respuesta correcta es la 2 porque devuelve la fecha de alta de TODOS los usuarios, habria que filtrar por los que no ingresaron

--3 b

/*Da error debido a la integridad referencial. Como el ingreso tiene una FK hacia usuario, 
los usuarios no pueden ser deleteados cuando un ingreso los esta referenciado, 
porque quedarian los ingresos en un estado inconsistente*/

CREATE TRIGGER t1 ON Usuarios
INSTEAD OF DELETE
AS
BEGIN
	
	DELETE FROM Ingresos WHERE id_usuario IN (Select id_usuario FROM deleted)

	DELETE FROM Usuarios WHERE id_usuario IN (Select id_usuario FROM deleted)
END

------------------------------------------------------------------------------------------------
-------12/02/2019-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------


--3 a

SELECT nieto.nombre,
		nieto.apellido,
		abuelo.nombre,
		abuelo.apellido
FROM Persona nieto
JOIN Persona padre ON padre.id = nieto.su_padre_es
JOIN Persona abuelo ON abuelo.id = padre.su_padre_es

--3 b

SELECT padre.nombre AS 'Nombre',
		padre.apellido AS 'Apellido',
		COUNT(*) AS 'Cantidad de Hijos'
FROM Persona padre
JOIN Persona hijo ON hijo.su_padre_es = padre.id
GROUP BY padre.id, padre.nombre, padre.apellido

------------------------------------------------------------------------------------------------
-------25/09/2019-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

--3 a

SELECT nombreCaballo
FROM CARRERAS
JOIN CABALLOS caba ON caba.idCarrera = carre.id_carrera 
WHERE Fecha = GETDATE()
GROUP BY nombreCaballo
HAVING SUM(TotalApostado) = (SELECT TOP 1 SUM(TotalApostado)
							FROM CARRERAS car 
							JOIN CABALLOS cab ON cab.idCarrera = car.idCarrera 
							WHERE car.FECHA = GETDATE()  
							GROUP BY cab.NombreCaballo
							ORDER BY SUM(TotalApostado) ASC)


----
--!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
-- EL/ LOS que MAS/MENOS --> No puedo usar top tengo que filtrar por los que su atributo son = al top
--!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
----

--3 b

CREATE TRIGGER t1 ON CABALLOS
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	

	DECLARE c1 CURSOR FOR 
	SELECT * From

END


------------------------------------------------------------------------------------------------
-------26/02/2019-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

--3 A 

-- Como una tabla es vacia su producto cartesiano es vacio

--3 B

--ALTER TABLE dbo.Persona ADD CONSTRAINT FK_Persona_Ciudad FOREIGN KEY (ciudad) REFERENCES dbo.Ciudad.IdCiudad

CREATE TRIGGER t1 ON Persona
FOR INSERT, UPDATE
AS
BEGIN
	IF EXISTS(SELECT * 
				FROM inserted 
				LEFT JOIN Ciudad ON ciudad = IdCiudad 
				WHERE IdCiudad = NULL)
	BEGIN
		ROLLBACK
		RAISERROR('La columna ciudad debe apuntar a una Ciudad existente',16,1)
	END
END

CREATE TRIGGER t1 ON Ciudad
FOR DELETE
AS
BEGIN
	IF EXISTS(SELECT * 
				FROM inserted 
				JOIN Persona ON ciudad = IdCiudad)
	BEGIN
		ROLLBACK
		RAISERROR('No es posible borrar una Ciudad que esta sdiendo referenciada por una Persona',16,1)
	END
END

CREATE TABLE prueba_unique(
	id CHAR(10) UNIQUE
)

------------------------------------------------------------------------------------------------
-------27/09/2023-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

SELECT 1 FROM Cliente P 
INNER JOIN Factura PR ON P.clie_codigo = PR.fact_cliente
INNER JOIN Item_Factura C ON C.item_tipo+ C.item_numero+ C.item_sucursal = PR.fact_tipo+ PR.fact_numero+ PR.fact_sucursal
GROUP BY PR.fact_tipo+ PR.fact_numero+ PR.fact_sucursal

--Se pueden hacer consultas con funciones de grupo siempre y cuando sean solo esas consultas

------------------------------------------------------------------------------------------------
-------30/07/2024-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

--3 a

CREATE TRIGGER t1 ON Provincia
INSTEAD OF DELETE
AS 
BEGIN
	IF EXISTS (SELECT 1 FROM deleted P JOIN Ciudad C ON C.IDPCIA = P.IDPCIA)
	DELETE FROM Ciudad WHERE IDPCIA IN (SELECT IDPCIA FROM deleted)

	DELETE FROM Provincia WHERE IDPCIA IN (SELECT IDPCIA FROM deleted)  
END

--3 b

/* (Criterio QUIQUE --> Los SELECT nunca se bloquean) 
Ninguna de las anteriores. 
No se puede definir cual va a ser el resultado.
T2 --> El proceso A inserta correctamente a Argentina
T3 --> Aca dependiendo quien ejecuta primero pueden suceder 2 cosas:
			A) Si el proceso A ejecuta primero: El insert le va a dar error porque esta declarando 3 columnas y esta insertando 4.
												Al ser una transaccion, respeta la atomicidad y ninguna operacion es efectuada.
												Despues ejecutaria el proceso B y como el pais que inserto A se rollbackeo, se puede insertar el pais nuevamente.
			B) Si el proceso B ejecuta primero: El insert en B le va a dar error ya que la pk ya existe	
												Luego el proceso A daria el mismo error que en el otro caso, por lo que la tabla no tendria ninguna fila agregada.
												
												  

*/

------------------------------------------------------------------------------------------------
-------05/03/2024-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

--3 a

CREATE TABLE Nimeros(
	numero int primary key
)
GO 

EXECUTE pr_llenar_tabla --Inserta mas de 4 registros
GO

SELECT 1 
FROM Numeros t1, Numeros t2
WHERE t1.numero < t2.numero
GROUP BY t1.numero, t2.numero

--Cuantos Registros devuelve?

1
2
3
4
5

1,2 --4
1,3
1,4
1,5
2,3 --3
2,4
2,5  
3,4 --2
3,5 
4,5 -- 1

--Devuelve la sumatoria de i desde 1 hasta N - 1

--3 b
--Reescribir la siguiente consulta con una sola tabla en el from principal

SELECT MIN(t1.numero) AS valor1, MAX(t2.numero) AS valor2
FROM Numeros t1, Numeros t2
WHERE t1.numero > t2.numero


SELECT MIN(t1.numero) AS valor1, MAX(t2.numero) AS valor2
FROM Numeros t1
JOIN Numeros t2 ON t1.numero > t2.numero

--DEVUELVE EL SEGUNDO MINIMO Y EL SEGUNDO MAXIMO (Los primeros son descartados por la condicion)

------------------------------------------------------------------------------------------------
-------20/02/2024-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

--3 a

--Cantidad de feriados en 2012 = N

--alojamientos right joineado con feriados

--En principio como minimo devuelve los N feriados de 2012

--Pero despues agrupa por fechaCheckOut







/*RESPUESTA: 2 LA CONSULTA DEVUELVE COMO MAXIMO N FILAS
Este caso se daria si los feriados son todos en fechas distintas (no esta asegurado porque no es PK ni UNIQUE)
Y a cada Feriado le corresponde al menos 1 alojamiento que hizo checkout ese dia. (O solo 1 no podria tener checkout ese dia)

Esto se debe a que lo que define la atomicidad del resultado es la cantidad de distintos fechaCheckOut 
que les corresponda un feriado, podria ser + 1 para los feriados que no les corresponde ningun checkout 
donde se agruparia con el valor nulo (gracias al right join)

ENTONCES Por mas que hay mas fechas de checkout que feriados, el right join dice que 
si no le corresponde ningun feriado lo desestime. 

Por lo tanto en el mejor de los casos existe un checkOut para cada feriado
o existe un checkout para cada feriado, exceptuando un caso (valor null)

En cualquier otro caso la consulta retorna menos de n filas



*/


--3 b

--IGUAL QUE ANTES PERO CON LEFT JOIN Y AGRUPADO POR FECHA DEL FERIADO

--RESPUESTA: 4 LA RESPUESTA DA COMO MAXIMO N + 1 FILAS

/* Esto se debe a que el left join hace que me quede con todos los alojamientos a los que le corresponda o no un feriado,
luego agrupa por la fecha de feriado

Por lo que en el mejor de los casos a cada feriado (deben ser fechas distintas) le corresponde al menos un alojamiento, y ademas
existe al menos un alojamiento al que no le corresponde ningun feriado (quedandose con el valor null)

Entonces tendriamos 1 fila por cada feriado + 1 fila por el valor null*/


------------------------------------------------------------------------------------------------
-------27/02/2024-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

-- 3a. Te daban la siguiente consulta. 

SELECT 1 FROM PAIS P 
INNER JOIN PROVINCIA PR ON P.idpais = PR.idpais
INNER JOIN CIUDAD C ON C.idpcia = PR.idpcia
GROUP BY p.idpcia 

--Te aclaraban todos los joins eran entre PKs y FKs. Que ninguna tabla tenia una FK nula y ninguna tabla estaba vacia. 

/*Tenias que elegir entre distintas opciones que devolvio esa consulta y explicar poruqe. 
(No recuerdo bien las opciones,
 
A tenias que te devolvia una fila, 
B una fila por provincia, 
C que rompia en ejecucion, 
D en compilacion)

*/

/*RESPUESTA: CREO QUE NINGUNA (?

Porque te devuelve una fila por cada provincia a la cual le corresponda a algun pais, y que al menos tengo una ciudad 

*/


--3b 

--Te pidan hacer una consulta que te traiga para cada pais, el total de sus provincias y ciudades

SELECT pais_id AS 'PAIS',
		COUNT(DISTINCT prov_id) AS 'CANTIDAD DE PROVINCIAS',
		COUNT(ciud_id) AS 'CANTIDAD DE CIUDADES'
FROM PAIS
LEFT JOIN Provincia ON prov_pais = pais_id
LEFT JOIN Ciudad ON ciud_prov = prov_id AND prov_id IS NOT NULL 
GROUP BY pais_id

--Me marea un poco el doble Left Join, creo que en caso de que a un pais no le corresponda una provincia,
-- el campo prov_id seria NULL, por lo que si alguna Ciudad tiene una FK a provincia en NULL, tambien Joinearia por ahi no?

------------------------------------------------------------------------------------------------
-------18/10/2024-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
--REPETIDO EN
------------------------------------------------------------------------------------------------
-------XX/04/2024-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
 
--3 a

SELECT nieto.nombre AS 'Nombre Nieto',
		nieto.apellido AS 'Apellido Nieto',
		abuelo.nombre AS 'Nombre Abuelo',
		abuelo.apellido AS 'Apellido Abuelo'
FROM Persona nieto
JOIN Persona padre ON nieto.su_padre_es = padre.id
JOIN Persona abuelo ON padre.su_padre_es = abuelo.id

--3 b

--Como dice padres y no personas es JOIN y no LEFT JOIN

SELECT padre.nombre AS 'Nombre Padre',
		padre.apellido AS 'Apellido Padre',
		COUNT(*) AS 'Cantidad de hijos'
FROM Persona padre
JOIN Persona hijo ON hijo-su_padre_es = padre.id
GROUP BY padre.id, padre.nombre, padre.apellido

------------------------------------------------------------------------------------------------
-------23/07/2024-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

--3 a

SELECT U.username AS 'Nombre de Usuario',

		U.fecha_alta AS 'Fecha de Alta',

		U.detalle_estado AS 'Detalle Estado de Usuario',

		COUNT(UP.id_perfil) AS 'Cantidad de Perfiles', --cuento la columna y no * para no contabilizar los nulos

		(SELECT TOP 1 P.nombre_perfil
		FROM Usuario_Perfil UP
		JOIN Perfil P ON P.id_perfil = UP.id_perfil
		LEFT JOIN Login L ON L.id_perfil = P.id_perfil
		WHERE UP.id_usuario = U.id_usuario AND L.estado_login = 0
		GROUP BY P.id_perfil, P.nombre_perfil
		ORDER BY COUNT(L.id_perfil) DESC, L.id_perfil ASC 
		) AS 'Detalle Perfil del Usuario con mas Logins Fallidos',

		(SELECT COUNT(*) FROM Login WHERE id_usuario = U.id_usuario AND estado_login = 0) AS 'Logins Fallidos Totales' 
FROM Usuario U
LEFT JOIN Usuario_Perfil UP ON UP.id_usuario = U.id_usuario
GROUP BY U.id_usuario, U.username, U.fecha_alta, U.detalle_estado

--3 b

--Lo unico que no entendi es el renglon como PK asi que use el renglon como printf y le agregue un id al login

--EL LOGIN SOLO SE INSERTA
CREATE TRIGGER t1 ON Login
INSTEAD OF INSERT --INSTEAD OF POR LO DE NO GRABAR RENGLONES ADICIONALES EL MISMO DIA --> TRATAMIENTO INDIVIDUAL NO QUEDA OTRA QUE CURSOR
AS 
BEGIN
	DECLARE @id_usuario INTEGER(11), @estado_login INT, @fecha_login SMALLDATETIME, @id_login INTEGER(11), @id_perfil INTEGER(11), @flag_primer_ingreso, @renglon VARCHAR(255)
	
	DECLARE C1 CURSOR 
	FOR SELECT I.id_login, 
			I.id_usuario, 
			I.id_perfil
			I.estado_login, 
			I.fecha_hora, 
			CASE 
				WHEN U.password = '00x@T3st' AND (U.estado = 1 OR U.estado IS NULL) THEN 1
				ELSE 0
			END 
		FROM inserted I
		JOIN Usuario U ON 

	OPEN C1

	FETCH NEXT INTO @id_login, @id_usuario, @id_perfil, @estado_login, @fecha_login, @flag_primer_ingreso

	WHILE @@FETCH_STATUS = 0
	BEGIN
		IF @flag_primer_ingreso = 1
			BEGIN
				UPDATE estado = 1, detalle_estado = 'Activo' FROM Usuario WHERE id_usuario = @id_usuario
				SET @renglon = 'Primer Ingreso'
				SET @estado_login = 2
				INSERT INTO Login
				VALUES(@id_login, @id_usuario, @id_perfil, @fecha_login, @estado_login, @renglon)
			END

		ELSE IF (@estado_login = 1)
		BEGIN
			@renglon = "Login Exitoso"
			INSERT INTO Login
			VALUES(@id_login, @id_usuario, @id_perfil, @fecha_login, @estado_login, @renglon)
		END

		ELSE IF (@estado_login = 0)
		BEGIN
			IF (SELECT COUNT(*) FROM Login WHERE id_usuario = @id_usuario AND estado_login = 0 AND fecha_hora = @fecha_login) = 0
			BEGIN
				SET @renglon = "Ingreso Fallido"
				INSERT INTO Login
				VALUES(@id_login, @id_usuario, @id_perfil, @fecha_login, @estado_login, @renglon)
			END

			ELSE IF (SELECT COUNT(*) FROM Login WHERE id_usuario = @id_usuario AND estado_login = 0 AND fecha_hora = @fecha_login) = 2
				UPDATE estado = 0, detalle_estado = 'Bloqueado' FROM Usuario WHERE id = @id_usuario
		END


		FETCH NEXT INTO @id_login, @id_usuario, @id_perfil, @estado_login, @fecha_login, @flag_primer_ingreso
	END
END

------------------------------------------------------------------------------------------------
-------03/12/2024-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

--3 a

--RESPUESTA CORRECTA C: 
/*
Para devolver lo solicitado los JOIN con materia deberian ser LEFT JOIN.
Asi como esta cuando el labo no tenga asignado un horario en determinado dia,
las columnas del horario seran null, por lo que el JOIN con materia sera falso, 
haciendo que esas filas no sean mostradas. 
*/

--3 b

CREATE TRIGGER ON Horario
FOR INSERT, UPDATE
AS
BEGIN
	IF EXISTS (
				SELECT * 
				FROM inserted I
				JOIN Horario H ON H.materia_id = I.materia_id AND I.dia_id = H.dia_id
				WHERE I.labo_id <> H.labo_id
			  )
	BEGIN
		ROLLBACK
		RAISERROR('Una materia no puede estar asignada en el mismo dia en laboratorios diferentes', 16, 1)
	END
END

------------------------------------------------------------------------------------------------
-------10/12/2024-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

--3 a

--Una query donde tenías que explicar que devolvía 

SELECT a.nombre, b.nombre, c.nombre
FROM persona c 
LEFT JOIN persona b ON c.su_padre_es = b.id
LEFT JOIN persona a ON b.su_padre_es = a.id

/*
Esta consulta retorna a todas las personas, junto con su padre (en caso de que exista) y junto a su abuelo (en caso de que exista)
--En caso de que el padre no tenga padre el campo c.nombre sera null
--En caso de que el hijo no tenga padre los campo b.nombre y c.nombre seran null
*/


--3 b

-- Codificar la restricción de que no puede haber una relación cíclica entre padre e hijo o sea que A sea padre de B, B sea padre de C y a su vez A sea padre de C

CREATE TRIGGER t1 ON Persona
AS
BEGIN

	IF (SELECT COUNT(*) FROM inserted WHERE dbo.verificacion_relacion_ciclica(id, su_padre_es) = 1
	BEGIN
		ROLLBACK
		RAISERROR('No puede haber una relación cíclica entre padre e hijo')
	END
END


CREATE FUNCTION verificacion_relacion_ciclica(@id_hijo INT, @id_padre INT) 
RETURNS INT
AS
BEGIN
	DECLARE @ret INT = 0, @padre_aux INT

	SELECT @padre_aux = su_padre_es FROM Persona WHERE id = @id_padre

	IF @padre_aux = @id_hijo OR dbo.verificacion_relacion_ciclica(@id_hijo, @padre_aux)
	SET @ret = 1

	RETURN @ret
END

--solo estoy verificando que el hijo no aparezca en el arbol genealico, cualquier otro podria aparecer :(

--Se finge demencia??

------------------------------------------------------------------------------------------------
-------12/12/2023-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

--3 a

CREATE TRIGGER t1 ON Numeros
FOR INSERT
AS
BEGIN
	DECLARE @prox_clave INT

	SET @prox_clave = (SELECT n1.clave + 1
						FROM Numeros n1
						LEFT JOIN Numeros n2 ON n2.clave = n1.clave + 1
						WHERE n2.clave = NULL 
						ORDER BY n1.clave ASC)

	--Controlo que arranque desde 1 y que el prox valor libre sea la cantidad de filas + 1 (controlando que no haya valor libres en el medio)
	IF @prox_clave <> (SELECT COUNT(*) + 1 FROM Numeros) OR NOT EXISTS (SELECT 1 FROM Numeros WHERE clave = 1)
	BEGIN
		ROLLBACK
		RAISERROR('Los valores del campo clave deben ser consecutivos desde el 1', 16, 1)
	END
END

--2,3 5

--3 b

--No se puede utilizar la CONSTRAINT UNIQUE ya que este permite como maximo un solo valor null en esa columna en filas distintas

CREATE TRIGGER t1 ON Numeros
FOR INSERT
AS
BEGIN
	IF EXISTS (SELECT 1 FROM Numeros WHERE valor IS NOT NULL GROUP BY valor HAVING COUNT(*) > 1)
	BEGIN
		ROLLBACK
		RAISERROR('No se permiten tener valores repetidos en otra fila si no es nulo')
	END
END


------------------------------------------------------------------------------------------------
-------25/09/2019-------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

--3 a

--EL O LOS TOP --> NO PUEDO USAR SIMPLEMENTE TOP --> DEBO FILTRAR WHERE el atributo coincida con el top

SELECT NombreCaballo,
FROM CABALLOS CAB
JOIN CARRERAS CAR ON CAB.idCarrera = CAR.idCarrera
WHERE CAR.Fecha = GETDATE() AND CAB.Puesto = 1 AND TotalApostado IN (SELECT TOP 1 TotalApodtado 
																	FROM CABALLOS CAB
																	JOIN CARRERAS CAR ON CAR.idCarrera = CAB.idCarrera
																	WHERE CAR.Fecha = GETDATE() AND CAB.Puesto = 1
																	ORDER BY TotalApostado DESC)


--3 b

CREATE TRIGGER t2 ON CABALLOS
FOR INSERT, UPDATE
AS 
BEGIN
	DECLARE @flag INT

	SET @flag = (SELECT TOP 1 dbo.puestos_no_consecutivos_desde_el_1(idCarrera)
				FROM inserted
				GROUP BY idCarrera
				ORDER BY 1 DESC)

	IF @flag = 1
	BEGIN
		ROLLBACK
		RAISERROR('Los puestos de las carreras deben ser consecutivos desde el 1')
	END
END



CREATE FUNCTION puestos_no_consecutivos_desde_el_1(@id_carrera INT)
RETURNS INT
AS
BEGIN
	DECLARE @ret INT = 0

	IF NOT EXISTS (SELECT * FROM CABALLOS WHERE Puesto = 1 AND idCarrera = @id_carrera)
		OR (SELECT TOP 1 C1.Puesto + 1 
			FROM CABALLOS C1 
			LEFT JOIN CABALLOS C2 ON C1.Puesto + 1 = C2.Puesto AND C1.idCarrera = C2.idCarrera 
			WHERE C2.puesto IS NULL ORDER BY C1.Puesto ASC ) 
		<> 
	    (SELECT COUNT(*) + 1 FROM CABALLOS WHERE idCarrera = @id_carrera)
	SET @ret = 1

	RETURN @ret
END

