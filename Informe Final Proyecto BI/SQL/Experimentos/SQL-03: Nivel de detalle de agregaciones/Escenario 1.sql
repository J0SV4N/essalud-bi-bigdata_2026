USE DB_EsSalud_BI;
GO

SET NOCOUNT ON;
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- ESCENARIO 1: Agrupacion por establecimiento
PRINT 'ESCENARIO 1: POR ESTABLECIMIENTO';

SELECT
    IdEstablecimiento,
    COUNT_BIG(*) AS Cantidad_Registros,
    SUM(Cantidad) AS Total_Consultas
FROM dbo.FACT_ATENCION
GROUP BY IdEstablecimiento;

