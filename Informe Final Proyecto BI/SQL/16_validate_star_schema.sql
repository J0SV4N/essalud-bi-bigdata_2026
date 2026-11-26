USE DB_EsSalud_BI;
GO

-- VERIFICAR LAS 6 TABLAS
SELECT
    name AS NombreTabla,
    create_date AS FechaCreacion
FROM sys.tables
WHERE name LIKE 'DIM[_]%'
   OR name = 'FACT_ATENCION'
ORDER BY name;

-- VERIFICAR LAS CLAVES PRIMARIAS
SELECT
    T.name AS Tabla,
    K.name AS ClavePrimaria
FROM sys.key_constraints K
INNER JOIN sys.tables T
    ON K.parent_object_id = T.object_id
WHERE K.type = 'PK'
  AND (
      T.name LIKE 'DIM[_]%'
      OR T.name = 'FACT_ATENCION'
  )
ORDER BY T.name;

-- VERIFICAR LAS CLAVES FORANEAS
SELECT
    FK.name AS ClaveForanea,
    OBJECT_NAME(FK.parent_object_id)
        AS TablaOrigen,
    OBJECT_NAME(FK.referenced_object_id)
        AS TablaReferenciada
FROM sys.foreign_keys FK
WHERE FK.parent_object_id =
    OBJECT_ID('dbo.FACT_ATENCION')
ORDER BY FK.name;

-- VERIFICAR EL ESTADO INICIAL DE LAS TABLAS
SELECT 'DIM_TIEMPO' AS Tabla,
       COUNT_BIG(*) AS TotalRegistros
FROM dbo.DIM_TIEMPO

UNION ALL

SELECT 'DIM_RED', COUNT_BIG(*)
FROM dbo.DIM_RED

UNION ALL

SELECT 'DIM_ESTABLECIMIENTO', COUNT_BIG(*)
FROM dbo.DIM_ESTABLECIMIENTO

UNION ALL

SELECT 'DIM_UBICACION', COUNT_BIG(*)
FROM dbo.DIM_UBICACION

UNION ALL

SELECT 'DIM_ACTIVIDAD', COUNT_BIG(*)
FROM dbo.DIM_ACTIVIDAD

UNION ALL

SELECT 'FACT_ATENCION', COUNT_BIG(*)
FROM dbo.FACT_ATENCION;