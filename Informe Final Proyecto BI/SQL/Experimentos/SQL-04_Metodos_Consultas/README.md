# SQL-04: Comparación de métodos de consulta

En este experimento se comparó el rendimiento de tres métodos de consulta en SQL Server: subconsulta, CTE y tabla temporal, utilizando la base de datos de EsSalud.

## Objetivo

Identificar qué método presenta un mejor rendimiento considerando el tiempo de ejecución y las lecturas lógicas.

## Resultados

La subconsulta y la CTE obtuvieron un tiempo promedio de 17.33 ms, mientras que la tabla temporal obtuvo 21.67 ms. Los tres métodos devolvieron los mismos resultados.

## Ejecución

Ejecutar los scripts SQL del 01 al 05 en orden. Se incluyen las evidencias, gráficos y resultados obtenidos durante las pruebas.

## Conclusión

La subconsulta y la CTE presentaron un mejor rendimiento en este experimento. No se controló la caché durante las mediciones.
