# Simulacros 2026

Transcripción de los dos enunciados del plan, con la sintaxis y la puntuación ordenadas para leerlos en pantalla. Los puntajes y los datos de los ejercicios corresponden a las fotos.

## Diciembre de 2026 — Usuarios e Ingresos

Para aprobar, se requieren **6 puntos y al menos un práctico correcto**. Especificar el motor en los ejercicios de código. Cada V/F suma 1 si está bien y resta 1 si está mal. Cada desarrollo y cada práctico valen 2 puntos.

### Verdadero o falso

1.a) La complejidad computacional mide el espacio de las estructuras que usa un algoritmo al ejecutarse.

1.b) La cantidad de nodos de un árbol de Huffman está dada por 2N − 1, siendo N la cantidad de caracteres a comprimir.

### Desarrollo

Responder exactamente lo solicitado, en no más de 30 renglones por respuesta.

2.a) Explicar el método de árbol B como medio de acceso a datos.

2.b) Mencionar dos objetos de base de datos que se puedan usar para brindar seguridad y describir cómo usar cada uno.

### Práctica

![Usuarios e Ingresos relacionados por idUsuario](../../01-resumen-unificado/diagramas/usuarios-ingresos.svg)

```sql
CREATE TABLE Usuarios (
    idUsuario int PRIMARY KEY,
    nombre nvarchar(100) NOT NULL,
    apellido nvarchar(100) NOT NULL,
    FechaAlta date NOT NULL
);
GO

CREATE TABLE Ingresos (
    idUsuario int NOT NULL REFERENCES Usuarios,
    Fecha date NOT NULL
);
GO
```

3.a) Escribir una consulta que para cada usuario muestre su ID y la fecha de su último ingreso. El primer ingreso es el día de alta y la tabla Ingresos se empieza a cargar con el segundo acceso. No se pueden utilizar funciones de usuario ni subconsultas en el FROM.

3.b) Crear un trigger que realice el borrado en cascada de los registros de Ingresos al eliminar un usuario.

[Foto compartida el 03/12/2026](../recopilatorio/2026/final-2026-12-compartido-03.jpg)

## 28 de julio de 2026 — Carreras y Caballos

Para aprobar, se requieren **6 puntos y al menos un práctico correcto**. Especificar el motor en los ejercicios de código. Cada V/F suma 1 si está bien y resta 1 si está mal. Cada desarrollo y cada práctico valen 2 puntos.

### Verdadero o falso

1.a) Las funciones de hash provocan colisiones.

1.b) Las funciones de complejidad computacional pueden ser descendentes a medida que aumenta el valor del eje x.

### Desarrollo

Responder exactamente lo solicitado, en no más de 30 renglones por respuesta.

2.a) Explicar las principales diferencias entre árbol B+ y hashing para el acceso a los datos.

2.b) Mencionar dos objetos de base de datos que se puedan usar para brindar seguridad y explicar cómo emplearlos.

### Práctica

3.a) Dada la siguiente consulta y sabiendo que se ejecuta sin errores, indicar cuál es la opción correcta.

```sql
SELECT R2.idCarrera, COUNT(*) AS Cantidad,
       SUM(R1.totalApostado) AS Total1,
       SUM(R2.totalApostado) AS Total2
FROM Carreras R1
INNER JOIN Carreras R2 ON R1.idCarrera = R2.idCarrera
INNER JOIN Caballos H ON R1.idCaballo = H.idCaballo
WHERE R1.posicion = 1
GROUP BY R2.idCarrera;
```

| Opción | Filas | Cantidad | Columnas de totales |
| --- | --- | --- | --- |
| A | Una por carrera donde haya un caballo en posición 1 | Cantidad de caballos de la carrera | Total1 siempre es igual a Total2 |
| B | Una por carrera | Cantidad de caballos de la carrera | Total1 siempre es igual a Total2 |
| C | Una por carrera donde haya un caballo en posición 1 | Cantidad de caballos de la carrera | Total1 no siempre es igual a Total2 |
| D | Una por carrera | Cantidad de caballos de la carrera | Total1 no siempre es igual a Total2 |
| E | Una por carrera donde haya un caballo en posición 1 | Siempre devuelve 1 | Total1 siempre es igual a Total2 |

3.b) Implementar esta regla de negocio: la posición de un caballo en una carrera nunca puede superar la cantidad de participantes.

[Foto del 28/07/2026](../recopilatorio/2026/final-2026-07-28.jpg)
