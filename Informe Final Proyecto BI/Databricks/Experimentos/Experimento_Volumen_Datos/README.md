
# Experimento 2: Volumen de datos

**Proyecto:** BI para EsSalud  
**Plataforma:** Databricks Free Edition  
**Tecnología:** PySpark

## 1. Objetivo

Comparar el tiempo de procesamiento de Spark usando distintas cantidades de registros del archivo `essalud_experimento.csv`.

## 2. Dataset utilizado

- Registros: 108,019.
- Columnas: 14.
- Tamaño: 13.95 MB.
- Formato: CSV.
- Separador: punto y coma (;).

## 3. Escenarios y resultados

Se probaron tres volúmenes de datos y se realizaron tres repeticiones por cada uno.

| Volumen | Registros | Tiempo promedio |
|---|---:|---:|
| 25 % | 27,004 | 0.623 s |
| 50 % | 54,009 | 0.491 s |
| 100 % | 108,019 | 0.474 s |

## 4. Conclusión

En esta prueba, el escenario con todos los registros tuvo el menor tiempo promedio. Los resultados corresponden a las condiciones de ejecución de Databricks durante el experimento y pueden variar en otras ejecuciones.

## 5. Archivos

- `EXP_02_Volumen_Datos_EsSalud.ipynb`: código y resultados.
- `Evidencias/`: capturas del proceso y de los resultados.
