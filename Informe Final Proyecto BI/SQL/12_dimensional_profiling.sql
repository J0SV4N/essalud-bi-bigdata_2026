USE DB_EsSalud_BI;
GO

-- CONSULTA 01: Dimension Tiempo
SELECT COUNT(DISTINCT PERIODO) AS TotalPeriodos
FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA;


-- CONSULTA 02: Dimension Red
SELECT COUNT(DISTINCT SES_DESRED) AS TotalRedes
FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA;


-- CONSULTA 03: Dimension Establecimiento
SELECT COUNT_BIG(*) AS TotalEstablecimientos
FROM
(
    SELECT DISTINCT
        SES_DESRED,
        SES_DESCAS
    FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA
) AS Establecimientos;


-- CONSULTA 04: Dimension Ubicacion
SELECT COUNT_BIG(*) AS TotalUbicaciones
FROM
(
    SELECT DISTINCT
        DEPARTAMENTO,
        PROVINCIA,
        DISTRITO,
        UBIGEO
    FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA
) AS Ubicaciones;


-- CONSULTA 05: Dimension Actividad
SELECT COUNT_BIG(*) AS TotalCombinaciones
FROM
(
    SELECT DISTINCT
        DES_GRU,
        DES_ACT,
        DES_SER
    FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA
) AS Actividades;

-- CONSULTA 06: Establecimientos con varios UBIGEO

SELECT
    SES_DESRED,
    SES_DESCAS,
    COUNT(DISTINCT UBIGEO) AS TotalUbigeos
FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA
GROUP BY
    SES_DESRED,
    SES_DESCAS
HAVING COUNT(DISTINCT UBIGEO) > 1
ORDER BY TotalUbigeos DESC;

-- CONSULTA 07: Granularidad del modelo estrella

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
)
SELECT
    COUNT_BIG(*) AS TotalCombinaciones,

    SUM(TotalRegistros) AS TotalRegistrosOrigen,

    SUM(CASE
        WHEN TotalRegistros > 1 THEN 1
        ELSE 0
    END) AS CombinacionesRepetidas,

    MAX(TotalRegistros) AS MaxRegistrosPorCombinacion

FROM Granularidad;

-- CONSULTA 08: Campos dimensionales faltantes

SELECT
    SUM(CASE WHEN NULLIF(TRIM(SES_DESRED), '') IS NULL
        THEN 1 ELSE 0 END) AS RedesFaltantes,

    SUM(CASE WHEN NULLIF(TRIM(SES_DESCAS), '') IS NULL
        THEN 1 ELSE 0 END) AS EstablecimientosFaltantes,

    SUM(CASE WHEN NULLIF(TRIM(UBIGEO), '') IS NULL
        THEN 1 ELSE 0 END) AS UbigeosFaltantes,

    SUM(CASE WHEN NULLIF(TRIM(DES_ACT), '') IS NULL
        THEN 1 ELSE 0 END) AS ActividadesFaltantes,

    SUM(CASE WHEN NULLIF(TRIM(DES_GRU), '') IS NULL
        THEN 1 ELSE 0 END) AS GruposFaltantes

FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA;