USE DB_EsSalud_BI_REPLICA;
GO
-- Activar plan real con Ctrl+M antes de ejecutar.
SELECT IdRed, SUM(Cantidad) AS Total_Cantidad
FROM dbo.FACT_ATENCION
WHERE IdTiempo = 201612
GROUP BY IdRed
ORDER BY Total_Cantidad DESC;