# SQL-02 - Prueba de índices

**Proyecto:** BI para EsSalud  
**Plataforma:** Microsoft SQL Server  
**Base de datos:** `DB_EsSalud_BI`  
**Tabla:** `dbo.FACT_ATENCION`

## 1. Objetivo

Revisar los índices de la tabla y probar la creación de uno nuevo sobre `IdEstablecimiento`.

## 2. Desarrollo

Primero se revisaron las columnas y los índices existentes. Después se ejecutó una consulta que agrupa los registros por establecimiento y calcula la cantidad de filas y la suma de `Cantidad`.

Posteriormente, se activaron las estadísticas de SQL Server y se creó el índice `IX_FACT_ATENCION_Establecimiento`, de tipo `NONCLUSTERED`, sobre `IdEstablecimiento`, incluyendo `Cantidad`.

## 3. Resultados obtenidos

Antes de crear el índice, la consulta registró:

| Métrica | Resultado |
|---|---:|
| Lecturas lógicas | 716 |
| Lecturas físicas | 0 |
| Scan count | 1 |

La verificación confirmó que el nuevo índice fue creado correctamente.

No se dispone de una medición posterior comparable, por lo que no se afirma que el índice haya mejorado el rendimiento.

## 4. Archivos

- `sql exp 2.sql`: revisión, consulta y creación del índice.
- `Evidencias/`: capturas de ejecución y verificación.
