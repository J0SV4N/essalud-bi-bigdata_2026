
USE DB_EsSalud_BI
GO

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'FACT_ATENCION'
ORDER BY ORDINAL_POSITION

SELECT
    name AS Nombre_Indice,
    type_desc AS Tipo_Indice,
    is_primary_key AS Es_Clave_Primaria
FROM sys.indexes
WHERE object_id = OBJECT_ID('dbo.FACT_ATENCION')

SELECT TOP 10
    IdEstablecimiento,
    COUNT(*) AS Cantidad_Registros,
    SUM(Cantidad) AS Total_Consultas
FROM dbo.FACT_ATENCION
GROUP BY IdEstablecimiento
ORDER BY COUNT(*) DESC

SET STATISTICS IO ON
SET STATISTICS TIME ON

SELECT TOP 10
    IdEstablecimiento,
    COUNT(*) AS Cantidad_Registros,
    SUM(Cantidad) AS Total_Consultas
FROM dbo.FACT_ATENCION
GROUP BY IdEstablecimiento
ORDER BY COUNT(*) DESC

SET STATISTICS IO OFF
SET STATISTICS TIME OFF

CREATE NONCLUSTERED INDEX IX_FACT_ATENCION_Establecimiento
ON dbo.FACT_ATENCION (IdEstablecimiento)
INCLUDE (Cantidad)
GO

-- Verificar que se creó correctamente
SELECT
    name AS Nombre_Indice,
    type_desc AS Tipo_Indice
FROM sys.indexes
WHERE object_id = OBJECT_ID('dbo.FACT_ATENCION')

SELECT
    i.name AS Nombre_Indice,
    i.type_desc AS Tipo_Indice
FROM sys.indexes AS i
INNER JOIN sys.tables AS t
    ON i.object_id = t.object_id
WHERE t.name = 'FACT_ATENCION'