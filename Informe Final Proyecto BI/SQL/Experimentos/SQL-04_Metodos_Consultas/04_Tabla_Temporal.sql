USE DB_EsSalud_BI_REPLICA;
GO
SET STATISTICS TIME ON;
SET STATISTICS IO ON;
DECLARE @Intento INT = 1;
WHILE @Intento <= 3
BEGIN
 PRINT 'MEDICION ' + CAST(@Intento AS VARCHAR(10));
SELECT IdRed, SUM(Cantidad) AS Total_Cantidad INTO #ResumenTemporal FROM dbo.FACT_ATENCION GROUP BY IdRed;
SELECT IdRed, Total_Cantidad FROM #ResumenTemporal WHERE Total_Cantidad > 0 ORDER BY Total_Cantidad DESC;
DROP TABLE #ResumenTemporal;
 SET @Intento = @Intento + 1;
END;
SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
