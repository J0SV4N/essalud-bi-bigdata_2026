USE DB_EsSalud_BI;
GO

-- Verificar registros importados
SELECT COUNT_BIG(*) AS TotalRegistros
FROM dbo.STG_IMPORTACION_CSV;
GO

-- Verificar periodos
SELECT COUNT(DISTINCT PERIODO) AS TotalPeriodos
FROM dbo.STG_IMPORTACION_CSV;
GO

-- Visualizar los datos importados
SELECT TOP 20 *
FROM dbo.STG_IMPORTACION_CSV;
GO