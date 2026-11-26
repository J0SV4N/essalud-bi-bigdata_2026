USE master;
GO

SELECT
    'Original menos Replica' AS Comparacion,
    COUNT_BIG(*) AS Diferencias
FROM (
    SELECT * FROM DB_EsSalud_BI.dbo.FACT_ATENCION
    EXCEPT
    SELECT * FROM DB_EsSalud_BI_REPLICA.dbo.FACT_ATENCION
) AS A

UNION ALL

SELECT
    'Replica menos Original',
    COUNT_BIG(*)
FROM (
    SELECT * FROM DB_EsSalud_BI_REPLICA.dbo.FACT_ATENCION
    EXCEPT
    SELECT * FROM DB_EsSalud_BI.dbo.FACT_ATENCION
) AS B;
GO


SELECT
    'ORIGINAL' AS BaseDatos,
    COUNT_BIG(*) AS RegistrosAsistenciales,
    SUM(CAST(TotalConsultas AS BIGINT)) AS TotalConsultas,
    SUM(CAST(NumeroMedicos AS BIGINT)) AS MedicosRegistrados,
    SUM(CAST(ConsultoriosFisicos AS BIGINT)) AS ConsultoriosFisicos,
    SUM(CAST(ConsultoriosFuncionales AS BIGINT)) AS ConsultoriosFuncionales,
    SUM(CAST(BrechaConsultorios AS BIGINT)) AS BrechaConsultorios
FROM DB_EsSalud_BI.dbo.VW_INDICADORES_ASISTENCIALES

UNION ALL

SELECT
    'REPLICA',
    COUNT_BIG(*),
    SUM(CAST(TotalConsultas AS BIGINT)),
    SUM(CAST(NumeroMedicos AS BIGINT)),
    SUM(CAST(ConsultoriosFisicos AS BIGINT)),
    SUM(CAST(ConsultoriosFuncionales AS BIGINT)),
    SUM(CAST(BrechaConsultorios AS BIGINT))
FROM DB_EsSalud_BI_REPLICA.dbo.VW_INDICADORES_ASISTENCIALES;
GO