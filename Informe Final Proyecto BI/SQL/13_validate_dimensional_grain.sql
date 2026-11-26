USE DB_EsSalud_BI;
GO

-- CONSULTA 01: Ubicaciones de Leoncio Prado

SELECT
    SES_DESRED,
    SES_DESCAS,
    DEPARTAMENTO,
    PROVINCIA,
    DISTRITO,
    UBIGEO,
    MIN(PERIODO) AS PrimerPeriodo,
    MAX(PERIODO) AS UltimoPeriodo,
    COUNT_BIG(*) AS TotalRegistros
FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA
WHERE SES_DESRED = N'HUANUCO'
  AND SES_DESCAS = N'LEONCIO PRADO'
GROUP BY
    SES_DESRED,
    SES_DESCAS,
    DEPARTAMENTO,
    PROVINCIA,
    DISTRITO,
    UBIGEO
ORDER BY PrimerPeriodo;

-- CONSULTA 02: Repeticiones por actividad

WITH Granularidad AS
(
    SELECT
        PERIODO,
        SES_DESRED,
        SES_DESCAS,
        DEPARTAMENTO,
        PROVINCIA,
        DISTRITO,
        UBIGEO,
        DES_GRU,
        DES_ACT,
        DES_SER,
        COUNT_BIG(*) AS TotalRegistros
    FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA
    GROUP BY
        PERIODO,
        SES_DESRED,
        SES_DESCAS,
        DEPARTAMENTO,
        PROVINCIA,
        DISTRITO,
        UBIGEO,
        DES_GRU,
        DES_ACT,
        DES_SER
    HAVING COUNT_BIG(*) > 1
)
SELECT
    DES_ACT AS Actividad,
    COUNT_BIG(*) AS CombinacionesRepetidas,
    SUM(TotalRegistros) AS RegistrosInvolucrados,
    SUM(TotalRegistros - 1) AS RegistrosAdicionales,
    MAX(TotalRegistros) AS MaxRepeticiones
FROM Granularidad
GROUP BY DES_ACT
ORDER BY RegistrosAdicionales DESC;

-- CONSULTA 03: Detalle de combinaciones repetidas

SELECT TOP (30)
    PERIODO,
    SES_DESRED,
    SES_DESCAS,
    DEPARTAMENTO,
    PROVINCIA,
    DISTRITO,
    UBIGEO,
    DES_GRU,
    DES_ACT,
    DES_SER,
    COUNT_BIG(*) AS TotalRegistros,
    COUNT(DISTINCT CANTIDAD) AS CantidadesDistintas,
    MIN(CANTIDAD) AS CantidadMinima,
    MAX(CANTIDAD) AS CantidadMaxima
FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA
GROUP BY
    PERIODO,
    SES_DESRED,
    SES_DESCAS,
    DEPARTAMENTO,
    PROVINCIA,
    DISTRITO,
    UBIGEO,
    DES_GRU,
    DES_ACT,
    DES_SER
HAVING COUNT_BIG(*) > 1
ORDER BY TotalRegistros DESC,
         PERIODO,
         SES_DESRED,
         SES_DESCAS;

-- CONSULTA 04: Integridad geografica

SELECT
    SUM(CASE
        WHEN NULLIF(TRIM(DEPARTAMENTO), '') IS NULL
        THEN 1 ELSE 0
    END) AS DepartamentosFaltantes,

    SUM(CASE
        WHEN NULLIF(TRIM(PROVINCIA), '') IS NULL
        THEN 1 ELSE 0
    END) AS ProvinciasFaltantes,

    SUM(CASE
        WHEN NULLIF(TRIM(DISTRITO), '') IS NULL
        THEN 1 ELSE 0
    END) AS DistritosFaltantes,

    SUM(CASE
        WHEN UBIGEO IS NULL
          OR LEN(TRIM(UBIGEO)) <> 6
          OR UBIGEO LIKE '%[^0-9]%'
        THEN 1 ELSE 0
    END) AS UbigeosFormatoInvalido

FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA;