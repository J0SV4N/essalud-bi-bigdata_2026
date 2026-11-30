# Experimento: Rendimiento con y sin Cache

**Proyecto:** BI para EsSalud  
**Plataforma:** Databricks Free Edition  
**Tecnología:** PySpark

## 1. Objetivo

Comparar el tiempo de procesamiento de una consulta utilizando dos escenarios: sin cache y con cache, para observar las diferencias de rendimiento en Databricks.

## 2. Dataset utilizado

- Registros: 108,019.
- Columnas: 14.
- Formato: CSV.
- Separador: punto y coma (;).

## 3. Escenarios y resultados

Se realizaron tres repeticiones por cada escenario.

| Escenario | Tiempo promedio |
|---|---:|
| Sin cache | 0.690 s |
| Con cache | 0.801 s |

## 4. Conclusión

En esta ejecución, el escenario sin cache obtuvo un menor tiempo promedio. Esto demuestra que el uso de cache no siempre reduce el tiempo de procesamiento, ya que también depende de las condiciones del entorno.

## 5. Archivos

- `EXP_04_Rendimiento_Cache_EsSalud.ipynb`: notebook con el código y los resultados.
- `Guia_Experimento_Rendimiento_Cache_EsSalud.docx`: guía del procedimiento.
- `Evidencias/`: capturas de la ejecución.
