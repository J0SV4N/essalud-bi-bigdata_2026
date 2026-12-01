# Experimentos de SQL Server

**Proyecto:** BI para EsSalud  
**Plataforma:** Microsoft SQL Server  
**Base de datos:** DB_EsSalud_BI

## Descripción

Esta carpeta reúne los experimentos realizados en SQL Server para evaluar el comportamiento, rendimiento y procesamiento de los datos utilizados en el proyecto de Business Intelligence de EsSalud.

## Experimentos realizados

### SQL-01: Volumen de datos
Evaluación del tiempo de ejecución al aumentar la cantidad de registros de la tabla FACT_ATENCION utilizando escenarios de 1x, 2x y 4x.

### SQL-02: Prueba de índices
Revisión de los índices existentes y creación de un índice NONCLUSTERED sobre IdEstablecimiento.

### SQL-03: Nivel de detalle de agregaciones
Comparación del tiempo de procesamiento al agrupar los registros por establecimiento, actividad y red.

## Organización

Cada experimento contiene:

- README.md: objetivo, desarrollo y resultados.
- Scripts SQL: código utilizado en las pruebas.
- Evidencias/: capturas de ejecución y resultados.

## Herramientas utilizadas

- Microsoft SQL Server.
- SQL Server Management Studio (SSMS).
- Base de datos DB_EsSalud_BI.
