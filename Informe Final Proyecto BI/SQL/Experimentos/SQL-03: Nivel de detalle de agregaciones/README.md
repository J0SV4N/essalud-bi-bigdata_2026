# SQL-03 - Nivel de detalle de agregaciones

**Proyecto:** BI para EsSalud  
**Plataforma:** SQL Server  
**Base de datos:** `DB_EsSalud_BI`  
**Tabla:** `dbo.FACT_ATENCION`

## 1. Objetivo

Evaluar cómo cambia el tiempo de ejecución de SQL Server al realizar agrupaciones con diferentes niveles de detalle sobre los registros de atenciones de EsSalud.

## 2. Escenarios utilizados

Se realizaron tres pruebas:

- Escenario 1: agrupación por establecimiento.
- Escenario 2: agrupación por establecimiento y actividad.
- Escenario 3: agrupación por red, establecimiento y actividad.

## 3. Resultados obtenidos

| Escenario | CPU | Tiempo transcurrido |
|---|---:|---:|
| Establecimiento | 46 ms | 43 ms |
| Establecimiento y actividad | 94 ms | 225 ms |
| Red, establecimiento y actividad | 110 ms | 264 ms |

### Lecturas de SQL Server

| Escenario | Lecturas lógicas | Lecturas físicas |
|---|---:|---:|
| 1 | 716 | 3 |
| 2 | 716 | 0 |
| 3 | 716 | 0 |

## 4. Conclusión

El tercer escenario presentó el mayor tiempo de ejecución, mientras que el primero obtuvo el menor. Los resultados muestran diferencias en el procesamiento según el nivel de agrupación utilizado.

Las mediciones corresponden a las condiciones de ejecución de SQL Server durante el experimento.

## 5. Archivos

- Scripts SQL: código de los tres escenarios.
- `Evidencias/`: capturas de ejecución y resultados.
