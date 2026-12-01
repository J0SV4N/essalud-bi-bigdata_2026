# SQL-02 -- Prueba de índices

**Base de datos:** `DB_EsSalud_BI`\
**Tabla:** `dbo.FACT_ATENCION`

## Objetivo

Revisar los índices de la tabla y probar la creación de uno nuevo sobre
`IdEstablecimiento`.

## Desarrollo

Primero se revisaron las columnas y los índices existentes. Después se
ejecutó una consulta que agrupa los registros por establecimiento y
calcula la cantidad de filas y la suma de `Cantidad`.

Se activaron las estadísticas de SQL Server para observar las lecturas y
los tiempos. Luego se creó el índice `IX_FACT_ATENCION_Establecimiento`,
de tipo `NONCLUSTERED`, sobre `IdEstablecimiento` e incluyendo
`Cantidad`. Finalmente, se comprobó que apareciera en la lista de
índices.

## Resultado observado

Antes de crear el índice, la consulta registró:

  Métrica              Resultado
  ------------------ -----------
  Lecturas lógicas           716
  Lecturas físicas             0
  Scan count                   1

La captura de verificación confirma que el nuevo índice quedó creado. En
el ZIP no se incluyó una captura de las estadísticas posteriores a su
creación, por lo que todavía no se puede comparar el rendimiento antes y
después.

## Archivos

-   `sql exp 2.sql`: revisión, consulta y creación del índice.
-   Capturas `1.png` a `5.png` y `verificacion_indice.png`.
