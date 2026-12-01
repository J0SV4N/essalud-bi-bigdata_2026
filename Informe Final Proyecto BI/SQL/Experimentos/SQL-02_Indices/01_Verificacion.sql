USE DB_EsSalud_BI_REPLICA;
GO
SELECT COUNT_BIG(*) AS Total_Registros FROM dbo.FACT_ATENCION;
EXEC sp_helpindex 'dbo.FACT_ATENCION';
SELECT IdTiempo, COUNT_BIG(*) AS Total_Registros FROM dbo.FACT_ATENCION GROUP BY IdTiempo ORDER BY Total_Registros DESC;