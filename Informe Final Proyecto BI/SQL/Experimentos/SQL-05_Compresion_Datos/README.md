# SQL-05: Compresión de datos

En este experimento se compararon tres tipos de almacenamiento en SQL Server: NONE, ROW y PAGE, utilizando 108 019 registros de la tabla FACT_ATENCION.

## Objetivo

Evaluar el espacio de almacenamiento, las lecturas lógicas y el tiempo de ejecución.

## Resultados

La compresión PAGE redujo el espacio reservado en un 64.36 % y las lecturas lógicas de 715 a 247. Sin embargo, NONE obtuvo el menor tiempo promedio de ejecución.

## Ejecución

Ejecutar los scripts del 01 al 06 en orden en la base de datos DB_EsSalud_BI_REPLICA. No se limpió la caché durante las pruebas.

## Conclusión

La compresión PAGE permitió ahorrar espacio y reducir las lecturas lógicas sin alterar los datos.
