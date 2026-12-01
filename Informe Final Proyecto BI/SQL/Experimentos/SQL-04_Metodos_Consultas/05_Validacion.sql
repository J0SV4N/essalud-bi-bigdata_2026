USE DB_EsSalud_BI_REPLICA;
GO
SELECT IdRed, SUM(Cantidad) AS Total_Cantidad INTO #Subconsulta FROM dbo.FACT_ATENCION GROUP BY IdRed HAVING SUM(Cantidad)>0;
;WITH Resumen AS (SELECT IdRed, SUM(Cantidad) AS Total_Cantidad FROM dbo.FACT_ATENCION GROUP BY IdRed)
SELECT * INTO #CTE FROM Resumen WHERE Total_Cantidad>0;
SELECT IdRed, SUM(Cantidad) AS Total_Cantidad INTO #Temporal FROM dbo.FACT_ATENCION GROUP BY IdRed;
DELETE FROM #Temporal WHERE Total_Cantidad<=0 OR Total_Cantidad IS NULL;
SELECT 'Subconsulta' AS Metodo, COUNT(*) AS Filas FROM #Subconsulta UNION ALL SELECT 'CTE', COUNT(*) FROM #CTE UNION ALL SELECT 'Tabla temporal', COUNT(*) FROM #Temporal;
SELECT 'Subconsulta vs CTE' AS Comparacion, COUNT(*) AS Diferencias FROM (SELECT * FROM #Subconsulta EXCEPT SELECT * FROM #CTE) AS D UNION ALL SELECT 'Subconsulta vs Temporal', COUNT(*) FROM (SELECT * FROM #Subconsulta EXCEPT SELECT * FROM #Temporal) AS D;
DROP TABLE #Subconsulta; DROP TABLE #CTE; DROP TABLE #Temporal;
