# Experimento 3: Calidad de datos

**Proyecto:** BI para EsSalud  
**Plataforma:** Databricks Free Edition  
**Tecnología:** PySpark

## 1. Objetivo

Evaluar la calidad del archivo `essalud_experimento.csv` mediante la identificación de valores NULL, campos vacíos, registros duplicados, valores distintos y columnas constantes.

## 2. Dataset utilizado

- Registros: 108,019.
- Columnas: 14.
- Formato: CSV.
- Separador: punto y coma (;).

## 3. Resultados obtenidos

Se realizaron comprobaciones de calidad sobre el dataset.

| Comprobación | Resultado |
|---|---:|
| Valores NULL | 0 |
| Campos vacíos | 0 |
| Registros duplicados | 0 |
| Columnas constantes | 3 |

Las columnas constantes identificadas fueron:

- `_c3`: Consulta Externa.
- `_c11`: 2023-06-12.
- `_c12`: 0.

## 4. Conclusión

El análisis no identificó valores NULL, campos vacíos ni registros duplicados. Sin embargo, se encontraron tres columnas constantes. Estos resultados permiten conocer la calidad de los datos antes de continuar con su procesamiento y análisis.

## 5. Archivos

- `EXP_03_Calidad_Datos_EsSalud.ipynb`: código y resultados.
- `Evidencias/`: capturas del proceso y de los resultados.
