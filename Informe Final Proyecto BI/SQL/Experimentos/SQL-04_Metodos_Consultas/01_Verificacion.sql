USE DB_EsSalud_BI_REPLICA;
GO
SELECT DB_NAME() AS Base_de_datos;
EXEC sp_helpindex 'dbo.FACT_ATENCION';
