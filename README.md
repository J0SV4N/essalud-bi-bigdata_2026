# Business Intelligence para EsSalud – Big Data 2026

**Curso:** Base de Datos Avanzado y Big Data  
**Universidad:** Universidad Privada del Norte  
**Ciclo:** VI  
**Periodo académico:** 2026-2

## 1. Descripción del proyecto

El proyecto consiste en el desarrollo de una solución de Business Intelligence para el análisis de los datos de consulta externa de EsSalud, correspondientes al periodo 2015-2022.

La solución permite identificar establecimientos con mayores necesidades de atención médica, analizar la disponibilidad de recursos y reconocer las brechas existentes entre la demanda y la capacidad de atención.

Para su desarrollo se utilizaron herramientas de gestión de bases de datos, procesamiento de datos y visualización de información.

## 2. Objetivo del proyecto

Desarrollar una solución tecnológica que facilite el análisis de la información de EsSalud y contribuya a la toma de decisiones relacionadas con la distribución de recursos médicos y la capacidad de atención de los establecimientos de salud.

## 3. Herramientas utilizadas

- Microsoft SQL Server.
- SQL Server Management Studio (SSMS).
- Databricks.
- Apache Spark.
- PySpark.
- Delta Lake.
- Microsoft Power BI.
- Python.
- GitHub.

## 4. Desarrollo de la solución

### Procesamiento de datos

Se realizó la limpieza, transformación y organización de los datos de consulta externa de EsSalud, preparando la información para su almacenamiento, procesamiento y análisis.

### SQL Server

Se implementó la base de datos DB_EsSalud_BI mediante un modelo dimensional, conformado por una tabla de hechos y sus respectivas dimensiones.

- FACT_ATENCION.
- DIM_TIEMPO.
- DIM_RED.
- DIM_ESTABLECIMIENTO.
- DIM_UBICACION.
- DIM_ACTIVIDAD.

También se realizaron pruebas de rendimiento, optimización, respaldo y restauración de la base de datos.

### Databricks

Se utilizó Apache Spark y PySpark para el procesamiento de los datos, realizando operaciones de lectura, transformación, agrupación y almacenamiento.

Asimismo, se desarrollaron experimentos para evaluar el rendimiento de diferentes técnicas de procesamiento.

### Power BI

Se desarrollaron tres dashboards para facilitar el análisis de la información relacionada con:

- Demanda de atención médica.
- Disponibilidad de recursos y capacidad de atención.
- Brechas y prioridad de atención de los establecimientos de salud.

## 5. Experimentación

Se desarrollaron diez experimentos, distribuidos entre SQL Server y Databricks, con la finalidad de evaluar el rendimiento de las herramientas utilizadas.

### Experimentos de SQL Server

| Código | Experimento |
|---|---|
| SQL-01 | Volumen de datos |
| SQL-02 | Prueba de índices simples y de cobertura |
| SQL-03 | Nivel de detalle de agregaciones |
| SQL-04 | Comparación de subconsultas, CTE y tablas temporales |
| SQL-05 | Compresión de datos NONE, ROW y PAGE |

### Experimentos de Databricks

Se realizaron cinco experimentos relacionados con el procesamiento y rendimiento de los datos mediante Apache Spark.

Las pruebas incluyen la comparación de técnicas de procesamiento y formatos de almacenamiento, entre ellos CSV y Delta.

Cada experimento cuenta con su documentación y las evidencias correspondientes.

## 6. Respaldo y replicación

Se realizaron procedimientos de respaldo, restauración y copia de los datos en SQL Server y Databricks.

En SQL Server se creó la base de datos DB_EsSalud_BI_REPLICA, verificando su disponibilidad, integridad y correspondencia con la base de datos original.

Estos procedimientos permitieron comprobar la recuperación y conservación de la información utilizada en el proyecto.

## 7. Organización del repositorio

- **Datos originales:** fuentes de información y recursos que respaldan la problemática del proyecto.
- **SQL:** scripts, modelo dimensional, experimentos, respaldo y restauración.
- **Databricks:** notebooks, procesamiento de datos, experimentos y evidencias.
- **Power BI:** dashboards y recursos de visualización.
- **Informe:** documento final del proyecto.
- **PPT:** presentación utilizada para la exposición del proyecto.

## 8. Resultados del proyecto

- Implementación de una base de datos dimensional.
- Limpieza y procesamiento de los datos de consulta externa.
- Desarrollo de tres dashboards en Power BI.
- Ejecución de cinco experimentos en SQL Server.
- Ejecución de cinco experimentos en Databricks.
- Implementación de procedimientos de respaldo y restauración.
- Elaboración del informe y presentación final.

## 9. Documentación y evidencias

El repositorio contiene los scripts, notebooks, capturas, gráficos, resultados y documentos generados durante el desarrollo del proyecto.

El informe final presenta de manera detallada los procedimientos realizados, los resultados de los experimentos y las conclusiones obtenidas.

## 10. Conclusiones

La implementación de la solución de Business Intelligence permitió organizar, procesar y analizar los datos de consulta externa de EsSalud.

El uso de SQL Server, Databricks y Power BI facilitó el análisis de la información y la identificación de establecimientos con mayores necesidades de atención.

Los experimentos realizados permitieron evaluar diferentes alternativas de optimización y reconocer sus ventajas según las características de los datos y las operaciones ejecutadas.

---

Proyecto académico desarrollado para el curso de Base de Datos Avanzado y Big Data – 2026.
