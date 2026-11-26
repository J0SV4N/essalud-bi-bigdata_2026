-- CONSULTA N° 01
SELECT
    COUNT_BIG(*) AS TotalRegistros,

    SUM(CASE
        WHEN NULLIF(TRIM(CANTIDAD), '') IS NULL
        THEN 1 ELSE 0
    END) AS CantidadesVacias,

    SUM(CASE
        WHEN NULLIF(TRIM(CANTIDAD), '') IS NOT NULL
         AND TRY_CONVERT(DECIMAL(19,4), CANTIDAD) IS NULL
        THEN 1 ELSE 0
    END) AS CantidadesInvalidas,

    SUM(CASE
        WHEN TRY_CONVERT(DECIMAL(19,4), CANTIDAD) < 0
        THEN 1 ELSE 0
    END) AS CantidadesNegativas,

    SUM(CASE
        WHEN TRY_CONVERT(DECIMAL(19,4), CANTIDAD) = 0
        THEN 1 ELSE 0
    END) AS CantidadesCero

FROM dbo.STG_CONSULTA_EXTERNA;

-- CONSULTA N° 02
SELECT
    DES_ACT AS ActividadOriginal,
    LEN(DES_ACT) AS Longitud,
    CONVERT(
        VARCHAR(1024),
        CONVERT(VARBINARY(512), DES_ACT),
        2
    ) AS RepresentacionHexadecimal,
    COUNT_BIG(*) AS TotalRegistros
FROM dbo.STG_CONSULTA_EXTERNA
GROUP BY DES_ACT
ORDER BY DES_ACT;

-- CONSULTA N° 03
SELECT
    DEPARTAMENTO,
    LEFT(UBIGEO, 2) AS CodigoDepartamento,
    COUNT_BIG(*) AS TotalRegistros
FROM dbo.STG_CONSULTA_EXTERNA
GROUP BY
    DEPARTAMENTO,
    LEFT(UBIGEO, 2)
ORDER BY
    CodigoDepartamento,
    DEPARTAMENTO;

-- CONSULTA N° 04
SELECT
    DEPARTAMENTO,
    PROVINCIA,
    DISTRITO,
    UBIGEO,
    COUNT_BIG(*) AS TotalRegistros
FROM dbo.STG_CONSULTA_EXTERNA
WHERE DEPARTAMENTO LIKE '%AZANGARO%'
GROUP BY
    DEPARTAMENTO,
    PROVINCIA,
    DISTRITO,
    UBIGEO;

-- CONSULTA N° 05

-- Cantidad de actividades diferentes
SELECT
    COUNT(DISTINCT DES_ACT) AS TotalActividades,
    COUNT(DISTINCT DES_SER) AS TotalServicios
FROM dbo.STG_CONSULTA_EXTERNA;

-- Combinaciones de actividad y servicio
SELECT COUNT_BIG(*) AS CombinacionesActividadServicio
FROM
(
    SELECT DISTINCT
        DES_ACT,
        DES_SER
    FROM dbo.STG_CONSULTA_EXTERNA
) AS Combinaciones;

-- Detalle de las combinaciones
SELECT
    DES_ACT,
    DES_SER,
    COUNT_BIG(*) AS TotalRegistros
FROM dbo.STG_CONSULTA_EXTERNA
GROUP BY
    DES_ACT,
    DES_SER
ORDER BY
    DES_ACT,
    DES_SER;