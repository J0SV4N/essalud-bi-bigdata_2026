
# Experimento: Comparación CSV vs Delta Lake

**Proyecto:** Business Intelligence para EsSalud.

## Objetivo
Comparar el rendimiento de CSV y Delta Lake durante la lectura y el procesamiento de los datos de consultas externas de EsSalud.

## Dataset
- Archivo: essalud_experimento.csv
- Registros: 108,019
- Columnas: 14
- Tamaño: 13.95 MB

## Resultados
| Formato | Tiempo promedio |
|---|---:|
| CSV | 1.619 segundos |
| Delta Lake | 0.684 segundos |

Reducción del tiempo promedio: 57.73 %.

## Contenido de esta carpeta
- Notebook de Databricks.
- Guía metodológica en Word.
- Evidencias de ejecución.
