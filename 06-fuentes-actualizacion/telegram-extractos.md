# Extractos del grupo de Telegram

Selección de mensajes de `Chat Grupo Telegram/result.json` usados para reconstruir las mesas y contextualizar las correcciones. Las fechas junto a los mensajes son las de publicación. Los relatos reflejan lo que compartieron quienes rindieron.

## 2 de diciembre de 2025 — Seguridad, Data Mining y vistas

El mensaje **3800**, publicado el 02/12/2025, empieza con «Final de hoy 2/12». La transcripción compartida contiene estos puntos (se normalizó la puntuación):

1. **V/F:** Heap Sort es un método de clasificación estable con complejidad promedio O(n log n). En Huffman, si un carácter tiene el código 0011, existe al menos otro cuyo código empieza con 001.
2. **Desarrollos:** «Desarrolle 2 objetos de una base de datos que sirven para brindar seguridad» y «Desarrolle el concepto de Datamining en cuanto a ejecucion,aplicacion,tipo y funcionalidad».
3. **Práctica:** la tabla `parametros` tiene una PK autonumérica y el resto de las columnas son `char(4)` que aceptan nulos. Indicar qué ocurre en cada sentencia del 3.a y explicar los errores. En 3.b, contar filas totales y filas donde `campo1` se pueda convertir a `int`.

```sql
CREATE VIEW vw_final
AS
SELECT campo1,campo2,campo3,campo4
FROM parametros
WHERE campo4 IS NOT NULL and campo3 IS NOT NULL
ORDER BY1
GO

INSERT INTO vw_final VALUES('val1',NULL,'val3',NULL)

SELECT * FROM vw_final

SELECT * FROM parametros
```

El mensaje **3802** del 03/12/2025 responde «Solo V o F» a la pregunta de si en esa mesa se justificaba el punto 1.

## 10 de febrero de 2026 — Hashing, aislamiento y carreras

El mensaje **3933**, publicado el 12/02/2026, reconstruye de memoria la mesa del 10/02. Los V/F trataban el cursor de una función recursiva y la forma de la matriz de adyacencia. Los desarrollos pedían comparar hashing con árbol B y explicar lectura no repetible y lectura sucia. El práctico usaba Carreras y Caballos, con una consulta y una regla para implementar mediante un trigger. El [compilado del grupo, pestaña Práctica Finales](https://docs.google.com/document/d/1lKQK4juA_BwxedK2KfHkfJBmoNYngXcvw4gftO6P-JY/edit?tab=t.wvm3qosedbes) completa la consigna con el control de puestos consecutivos desde 1.

## 3 de marzo de 2026 — Corrección de la práctica

En el mensaje **4008** del 03/03/2026 se reportó: «3a- ninguna de las anteriores y tenías q escribirla bien» y «3b- la opción 3 de interbloqueo». El mensaje **4012** atribuye esas respuestas a la revisión oral posterior al examen. [Foto del enunciado](../03-finales/recopilatorio/2026/final-2026-03-03.jpg)

## 19 de mayo de 2026 — Subconsultas en el FROM

- **4061**, del 20/05/2026: «Final de ayer... El 3b como se resuelve si no te deja usar un unión all haciendo un select en el from...».
- **4064–4067**, del 20/05/2026: se compartió una foto con dos tablas derivadas, cada una con TOP y ORDER BY, combinadas con UNION ALL. La anotación en la corrección objeta el SELECT en el FROM. En los mensajes siguientes se sugiere usar la subconsulta en el WHERE.
- **4168**, del 21/05/2026: otro mensaje de la misma conversación menciona que el ORDER BY del UNION se aplica al resultado completo. La diapositiva de cursada sobre UNION explica esa regla. [Diapositivas de SQL](cursada/sql.pptx)

La [foto del enunciado](../03-finales/recopilatorio/2026/final-2026-05-19.jpg) contiene la consigna de las cinco primeras y cinco últimas claves positivas. La [resolución en el capítulo de SQL](../01-resumen-unificado/Resumen-final-GDD.md#numeros-primeras-y-últimas-cinco-claves-positivas-19052026) aplica cada TOP en una subconsulta del WHERE.

## 14 de julio de 2026 — Ejercicio repetido

Los mensajes **4248–4253** del 14/07/2026 indican que se repitió el práctico de Alojamientos y Feriados del 20/02/2024. El mensaje **4253** describe dos desarrollos: niveles de aislamiento y anomalías de lectura, y definición, clasificación, usos y representación de grafos. [Enunciado de 2024 en el repo](../03-finales/recopilatorio/2024/20-02-24.jpg)

## 28 de julio y diciembre de 2026 — Fotos de los simulacros

- **4437–4440**, del 29/07/2026: la primera foto publicada se identificó en el chat como de otra fecha. El mensaje **4440** la reemplaza por la foto de la [mesa del 28/07/2026](../03-finales/recopilatorio/2026/final-2026-07-28.jpg).
- **4522–4523**, del 02/12 y 03/12/2026: se pidió la foto de la primera mesa de diciembre y se compartió el [enunciado de Usuarios e Ingresos](../03-finales/recopilatorio/2026/final-2026-12-compartido-03.jpg). El encabezado de la foto carece de fecha impresa. En el plan se identifica por el mes y por la fecha de publicación.
