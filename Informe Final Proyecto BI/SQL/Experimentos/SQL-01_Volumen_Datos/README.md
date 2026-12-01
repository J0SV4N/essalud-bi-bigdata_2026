# SQL-01 - Volumen de datos

**Proyecto:** BI para EsSalud  
**Plataforma:** Microsoft SQL Server  
**Base de datos:** `DB_EsSalud_BI`  
**Tabla:** `dbo.FACT_ATENCION`

## 1. Objetivo

Revisar cuánto tarda SQL Server en contar los registros cuando se aumenta el volumen de datos.

## 2. Escenarios y resultados

Se prepararon tres escenarios utilizando tablas temporales. Se realizaron tres pruebas de conteo por cada volumen.

| Escenario | Registros | Tiempo promedio |
|---|---:|---:|
| 1x | 108,019 | 11.538 ms |
| 2x | 216,038 | 22.089 ms |
| 4x | 432,076 | 44.681 ms |

## 3. Conclusión

En las pruebas, el tiempo aumentó a medida que creció la cantidad de registros. El escenario 4x tardó aproximadamente cuatro veces más que el escenario original.

Los registros añadidos son copias para la prueba y no representan nuevas atenciones reales.

## 4. Archivos

- `Script exp1.sql`: código de creación y medición de escenarios.
- `Evidencias/`: capturas del proceso y resultados.
