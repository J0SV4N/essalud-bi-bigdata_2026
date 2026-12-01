# SQL-01 -- Volumen de datos

**Base de datos:** `DB_EsSalud_BI`\
**Tabla:** `dbo.FACT_ATENCION`

## Objetivo

Revisar cuánto tarda SQL Server en contar los registros cuando se
aumenta el volumen de datos.

## Desarrollo

Se tomó la tabla `FACT_ATENCION` como base y se prepararon tres
escenarios con tablas temporales. Para el escenario 2x se duplicaron los
registros y para el 4x se repitieron cuatro veces. Luego se ejecutó un
conteo tres veces en cada escenario y se registraron los tiempos.

Los datos añadidos son copias para la prueba; no representan nuevas
atenciones reales.

## Resultados

  Escenario     Registros   Tiempo promedio
  ----------- ----------- -----------------
  1x              108 019         11.538 ms
  2x              216 038         22.089 ms
  4x              432 076         44.681 ms

## Comentario

En las pruebas, el tiempo aumentó a medida que creció la cantidad de
registros. El escenario 4x tardó aproximadamente cuatro veces más que el
escenario original. Este resultado corresponde a la consulta y al
entorno utilizados.

## Archivos

-   `Script exp1.sql`: script de creación y medición de los escenarios.
-   Capturas de pantalla: validación de registros y resultados de
    tiempo.
