USE DB_EsSalud_BI;
GO

-- CONSULTA 01: Validar correspondencia dimensional

SELECT
    COUNT_BIG(*) AS TotalRegistros,

    SUM(CASE WHEN T.IdTiempo IS NULL
        THEN 1 ELSE 0 END) AS SinTiempo,

    SUM(CASE WHEN R.IdRed IS NULL
        THEN 1 ELSE 0 END) AS SinRed,

    SUM(CASE WHEN E.IdEstablecimiento IS NULL
        THEN 1 ELSE 0 END) AS SinEstablecimiento,

    SUM(CASE WHEN U.IdUbicacion IS NULL
        THEN 1 ELSE 0 END) AS SinUbicacion,

    SUM(CASE WHEN A.IdActividad IS NULL
        THEN 1 ELSE 0 END) AS SinActividad

FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA S

LEFT JOIN dbo.DIM_TIEMPO T
    ON S.PERIODO = T.Fecha

LEFT JOIN dbo.DIM_RED R
    ON S.SES_DESRED = R.NombreRed

LEFT JOIN dbo.DIM_ESTABLECIMIENTO E
    ON S.SES_DESCAS = E.NombreEstablecimiento
    AND S.SES_DESRED = E.NombreRed

LEFT JOIN dbo.DIM_UBICACION U
    ON S.DEPARTAMENTO = U.Departamento
    AND S.PROVINCIA = U.Provincia
    AND S.DISTRITO = U.Distrito
    AND S.UBIGEO = U.Ubigeo

LEFT JOIN dbo.DIM_ACTIVIDAD A
    ON S.DES_GRU = A.GrupoActividad
    AND S.DES_ACT = A.Actividad
    AND S.DES_SER = A.Servicio;
GO


-- CONSULTA 02: Validar fecha de corte y cantidad

SELECT
    COUNT_BIG(*) AS TotalRegistros,

    SUM(CASE
        WHEN TRY_CONVERT(DATE, FECHA_CORTE, 112) IS NULL
        THEN 1 ELSE 0
    END) AS FechasCorteInvalidas,

    SUM(CASE
        WHEN TRY_CONVERT(BIGINT, CANTIDAD) IS NULL
        THEN 1 ELSE 0
    END) AS CantidadesInvalidas,

    MIN(TRY_CONVERT(BIGINT, CANTIDAD))
        AS CantidadMinima,

    MAX(TRY_CONVERT(BIGINT, CANTIDAD))
        AS CantidadMaxima

FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA;
GO