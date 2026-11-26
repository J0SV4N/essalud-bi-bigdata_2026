USE DB_EsSalud_BI;
GO

-- CONSULTA 01: Comparacion de registros

SELECT
    'STAGING LIMPIA' AS Tabla,
    COUNT_BIG(*) AS TotalRegistros
FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA

UNION ALL

SELECT
    'FACT_ATENCION',
    COUNT_BIG(*)
FROM dbo.FACT_ATENCION;

-- CONSULTA 02: Registros sin dimension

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

FROM dbo.FACT_ATENCION F

LEFT JOIN dbo.DIM_TIEMPO T
    ON F.IdTiempo = T.IdTiempo

LEFT JOIN dbo.DIM_RED R
    ON F.IdRed = R.IdRed

LEFT JOIN dbo.DIM_ESTABLECIMIENTO E
    ON F.IdEstablecimiento = E.IdEstablecimiento

LEFT JOIN dbo.DIM_UBICACION U
    ON F.IdUbicacion = U.IdUbicacion

LEFT JOIN dbo.DIM_ACTIVIDAD A
    ON F.IdActividad = A.IdActividad;


-- CONSULTA 03: Conciliacion de cantidades

WITH Origen AS
(
    SELECT
        DES_ACT AS Actividad,
        COUNT_BIG(*) AS RegistrosOrigen,
        SUM(CAST(CANTIDAD AS BIGINT))
            AS CantidadOrigen
    FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA
    GROUP BY DES_ACT
),
Destino AS
(
    SELECT
        A.Actividad,
        COUNT_BIG(*) AS RegistrosDestino,
        SUM(F.Cantidad) AS CantidadDestino
    FROM dbo.FACT_ATENCION F
    INNER JOIN dbo.DIM_ACTIVIDAD A
        ON F.IdActividad = A.IdActividad
    GROUP BY A.Actividad
)
SELECT
    COALESCE(O.Actividad, D.Actividad) AS Actividad,
    O.RegistrosOrigen,
    D.RegistrosDestino,
    O.CantidadOrigen,
    D.CantidadDestino,

    COALESCE(O.RegistrosOrigen, 0)
        - COALESCE(D.RegistrosDestino, 0)
        AS DiferenciaRegistros,

    COALESCE(O.CantidadOrigen, 0)
        - COALESCE(D.CantidadDestino, 0)
        AS DiferenciaCantidad

FROM Origen O
FULL OUTER JOIN Destino D
    ON O.Actividad = D.Actividad

ORDER BY Actividad;


-- CONSULTA 04: Distribucion temporal

SELECT
    T.Anio,
    T.Mes,
    COUNT_BIG(*) AS TotalRegistros

FROM dbo.FACT_ATENCION F

INNER JOIN dbo.DIM_TIEMPO T
    ON F.IdTiempo = T.IdTiempo

GROUP BY
    T.Anio,
    T.Mes

ORDER BY
    T.Anio,
    T.Mes;


-- CONSULTA 05: Registros con alerta de codificacion

SELECT
    A.Actividad,
    A.Servicio,
    A.AlertaCodificacion,
    COUNT_BIG(*) AS TotalRegistros

FROM dbo.FACT_ATENCION F

INNER JOIN dbo.DIM_ACTIVIDAD A
    ON F.IdActividad = A.IdActividad

WHERE A.AlertaCodificacion = 1

GROUP BY
    A.Actividad,
    A.Servicio,
    A.AlertaCodificacion;


-- CONSULTA 06: Consulta integrada del Data Mart

SELECT TOP (30)

    F.IdAtencion,
    T.Anio,
    T.Mes,
    R.NombreRed,
    E.NombreEstablecimiento,
    U.Departamento,
    U.Provincia,
    U.Distrito,
    U.Ubigeo,
    A.GrupoActividad,
    A.Actividad,
    A.Servicio,
    F.Cantidad,
    F.NumeroRegistros,
    F.FechaCorte

FROM dbo.FACT_ATENCION F

INNER JOIN dbo.DIM_TIEMPO T
    ON F.IdTiempo = T.IdTiempo

INNER JOIN dbo.DIM_RED R
    ON F.IdRed = R.IdRed

INNER JOIN dbo.DIM_ESTABLECIMIENTO E
    ON F.IdEstablecimiento = E.IdEstablecimiento

INNER JOIN dbo.DIM_UBICACION U
    ON F.IdUbicacion = U.IdUbicacion

INNER JOIN dbo.DIM_ACTIVIDAD A
    ON F.IdActividad = A.IdActividad

ORDER BY
    T.Fecha,
    R.NombreRed,
    E.NombreEstablecimiento,
    F.IdAtencion;