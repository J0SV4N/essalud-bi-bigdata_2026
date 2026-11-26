USE DB_EsSalud_BI;
GO

-- CONSULTA N° 01 Comprobar duplicados

WITH Duplicados AS
(
    SELECT
        PERIODO,
        SES_DESRED,
        SES_DESCAS,
        DES_GRU,
        DES_ACT,
        DES_SER,
        CANTIDAD,
        DEPARTAMENTO,
        PROVINCIA,
        DISTRITO,
        UBIGEO,
        FECHA_CORTE,
        COUNT_BIG(*) AS Repeticiones
    FROM dbo.STG_CONSULTA_EXTERNA
    GROUP BY
        PERIODO,
        SES_DESRED,
        SES_DESCAS,
        DES_GRU,
        DES_ACT,
        DES_SER,
        CANTIDAD,
        DEPARTAMENTO,
        PROVINCIA,
        DISTRITO,
        UBIGEO,
        FECHA_CORTE
    HAVING COUNT_BIG(*) > 1
)
SELECT
    COUNT_BIG(*) AS GruposDuplicados,
    COALESCE(SUM(Repeticiones - 1), 0)
        AS RegistrosDuplicadosAdicionales
FROM Duplicados;

-- CONSULTA N° 02 Investigar el establecimiento de Azángaro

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
FROM dbo.STG_CONSULTA_EXTERNA
WHERE DEPARTAMENTO LIKE '%AZANGARO%'
   OR PROVINCIA LIKE '%AZANGARO%'
   OR SES_DESCAS LIKE '%AZANGARO%'
   OR UBIGEO = '210201'
GROUP BY
    SES_DESRED,
    SES_DESCAS,
    DEPARTAMENTO,
    PROVINCIA,
    DISTRITO,
    UBIGEO
ORDER BY SES_DESCAS, UBIGEO;

-- CONSULTA N° 03 Identificar la actividad con caracteres incorrectos

SELECT
    DES_ACT AS ActividadOriginal,
    COUNT_BIG(*) AS TotalRegistros
FROM dbo.STG_CONSULTA_EXTERNA
GROUP BY DES_ACT
HAVING COUNT_BIG(*) = 272;

-- CONSULTA N° 04 Validar los períodos y cantidades
SELECT
    SUM(CASE
        WHEN PERIODO IS NULL
          OR LEN(TRIM(PERIODO)) <> 6
          OR TRY_CONVERT(
              DATE, TRIM(PERIODO) + '01', 112
          ) IS NULL
        THEN 1 ELSE 0
    END) AS PeriodosInvalidos,

    SUM(CASE
        WHEN TRY_CONVERT(DECIMAL(19,4), CANTIDAD)
          <> FLOOR(
              TRY_CONVERT(DECIMAL(19,4), CANTIDAD)
          )
        THEN 1 ELSE 0
    END) AS CantidadesDecimales,

    MIN(TRY_CONVERT(DECIMAL(19,4), CANTIDAD))
        AS CantidadMinima,

    MAX(TRY_CONVERT(DECIMAL(19,4), CANTIDAD))
        AS CantidadMaxima

FROM dbo.STG_CONSULTA_EXTERNA;

-- CONSULATA N° 05 Validar la transferencia entre ambas tablas

SELECT
    'STG_IMPORTACION_CSV' AS Tabla,
    COUNT_BIG(*) AS TotalRegistros
FROM dbo.STG_IMPORTACION_CSV

UNION ALL

SELECT
    'STG_CONSULTA_EXTERNA',
    COUNT_BIG(*)
FROM dbo.STG_CONSULTA_EXTERNA;