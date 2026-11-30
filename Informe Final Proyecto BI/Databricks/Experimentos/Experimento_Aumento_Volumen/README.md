# Experimento: Aumento del volumen de datos

**Proyecto:** BI para EsSalud  
**Plataforma:** Databricks Free Edition  
**Tecnología:** PySpark

## 1. Objetivo

Evaluar cómo cambia el tiempo de procesamiento de Spark al aumentar la cantidad de registros del dataset.

## 2. Escenarios y resultados

| Escenario | Registros | Tiempo promedio |
|---|---:|---:|
| 1x | 108,019 | 0.7011 s |
| 2x | 216,038 | 0.7479 s |
| 4x | 432,076 | 0.8921 s |

## 3. Conclusión

Al aumentar la cantidad de registros, el tiempo promedio también aumentó. Sin embargo, Spark pudo procesar los tres escenarios y mantener un buen rendimiento durante la prueba.

## 4. Archivos

- Código del experimento.
- Resultados de ejecución.
- Guía de replicación.
- Carpeta de evidencias.
