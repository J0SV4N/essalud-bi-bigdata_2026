# Experimentos de SQL Server

**Proyecto:** BI para EsSalud  
**Plataforma:** Microsoft SQL Server  
**Base de datos:** DB_EsSalud_BI

## Descripción

Esta carpeta reúne los cinco experimentos realizados en SQL Server para evaluar el comportamiento, rendimiento, almacenamiento y procesamiento de los datos utilizados en el proyecto de Business Intelligence de EsSalud.

## Experimentos realizados

### SQL-01: Volumen de datos

Evaluación del tiempo de ejecución al aumentar la cantidad de registros de la tabla FACT_ATENCION utilizando escenarios de 1x, 2x y 4x.

### SQL-02: Prueba de índices

Comparación del rendimiento de las consultas mediante tres escenarios: sin índice adicional, con índice simple y con índice de cobertura, considerando el tiempo de ejecución y las lecturas lógicas.

### SQL-03: Nivel de detalle de agregaciones

Comparación del tiempo de procesamiento al agrupar los registros por establecimiento, actividad y red.

### SQL-04: Comparación de métodos de consulta

Evaluación del rendimiento de las subconsultas, CTE y tablas temporales, considerando el tiempo de ejecución, las lecturas lógicas y la igualdad de los resultados.

### SQL-05: Compresión de datos

Comparación de los tipos de compresión NONE, ROW y PAGE para evaluar el espacio de almacenamiento, las lecturas lógicas y el tiempo de ejecución.

## Organización

Las carpetas de los experimentos incluyen los siguientes recursos, según corresponda:

- README.md: objetivo, desarrollo y resultados.
- Scripts SQL: código utilizado en las pruebas.
- Evidencias/: capturas de ejecución y resultados.
- Graficos/: comparación visual de los resultados.
- Archivos CSV: registro de las mediciones obtenidas.
- Documentación: descripción del procedimiento realizado.

## Herramientas utilizadas

- Microsoft SQL Server.
- SQL Server Management Studio (SSMS).
- Base de datos DB_EsSalud_BI.
- Base de datos DB_EsSalud_BI_REPLICA.

## Conclusión general

Los experimentos permitieron evaluar diferentes técnicas de procesamiento y optimización en SQL Server, identificando alternativas para mejorar el rendimiento de las consultas y aprovechar mejor los recursos de almacenamiento del proyecto BI para EsSalud.
