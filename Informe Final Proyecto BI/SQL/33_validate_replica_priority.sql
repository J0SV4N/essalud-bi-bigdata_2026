USE master;
GO

SELECT
    'ORIGINAL' AS BaseDatos,
    PrioridadMedica,
    COUNT_BIG(*) AS TotalRegistros
FROM DB_EsSalud_BI.dbo.VW_PRIORIZACION_ASISTENCIAL
GROUP BY PrioridadMedica

UNION ALL

SELECT
    'REPLICA',
    PrioridadMedica,
    COUNT_BIG(*)
FROM DB_EsSalud_BI_REPLICA.dbo.VW_PRIORIZACION_ASISTENCIAL
GROUP BY PrioridadMedica

ORDER BY PrioridadMedica, BaseDatos;
GO

SELECT
    'Original menos Replica' AS Comparacion,
    COUNT_BIG(*) AS Diferencias
FROM (
    SELECT *
    FROM DB_EsSalud_BI.dbo.VW_PRIORIZACION_ASISTENCIAL
    EXCEPT
    SELECT *
    FROM DB_EsSalud_BI_REPLICA.dbo.VW_PRIORIZACION_ASISTENCIAL
) AS A

UNION ALL

SELECT
    'Replica menos Original',
    COUNT_BIG(*)
FROM (
    SELECT *
    FROM DB_EsSalud_BI_REPLICA.dbo.VW_PRIORIZACION_ASISTENCIAL
    EXCEPT
    SELECT *
    FROM DB_EsSalud_BI.dbo.VW_PRIORIZACION_ASISTENCIAL
) AS B;
GO