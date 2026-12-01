USE DB_EsSalud_BI_REPLICA;
GO
SELECT DB_NAME() AS Base_de_datos;
SELECT COUNT(*) AS Total_Registros FROM dbo.FACT_ATENCION;
EXEC sp_spaceused 'dbo.FACT_ATENCION';
SELECT i.name,p.rows,p.data_compression_desc FROM sys.partitions p JOIN sys.indexes i ON p.object_id=i.object_id AND p.index_id=i.index_id WHERE p.object_id=OBJECT_ID('dbo.FACT_ATENCION');