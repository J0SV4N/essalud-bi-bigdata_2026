PRINT 'ESCENARIO 3: RED, ESTABLECIMIENTO Y ACTIVIDAD';

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT
    IdRed,
    IdEstablecimiento,
    IdActividad,
    COUNT_BIG(*) AS Cantidad_Registros,
    SUM(Cantidad) AS Total_Consultas
FROM dbo.FACT_ATENCION
GROUP BY IdRed, IdEstablecimiento, IdActividad;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;