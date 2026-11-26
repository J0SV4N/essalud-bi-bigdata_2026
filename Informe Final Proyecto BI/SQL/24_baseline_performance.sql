USE DB_EsSalud_BI;
GO

-- CONSULTA 01: Inventario de indices existentes

SELECT
    T.name AS NombreTabla,
    I.name AS NombreIndice,
    I.type_desc AS TipoIndice,
    I.is_primary_key AS EsClavePrimaria,
    I.is_unique AS EsUnico

FROM sys.indexes I

INNER JOIN sys.tables T
    ON I.object_id = T.object_id

WHERE T.name IN
(
    'FACT_ATENCION',
    'DIM_TIEMPO',
    'DIM_RED',
    'DIM_ESTABLECIMIENTO',
    'DIM_UBICACION',
    'DIM_ACTIVIDAD'
)
AND I.index_id > 0

ORDER BY
    T.name,
    I.index_id;
GO

-- CONSULTA 02: Espacio utilizado

SELECT
    T.name AS NombreTabla,

    SUM(
        CASE WHEN P.index_id IN (0, 1)
        THEN P.row_count ELSE 0 END
    ) AS TotalRegistros,

    CAST(
        SUM(P.reserved_page_count) * 8.0 / 1024
        AS DECIMAL(12, 3)
    ) AS EspacioReservadoMB,

    CAST(
        SUM(P.used_page_count) * 8.0 / 1024
        AS DECIMAL(12, 3)
    ) AS EspacioUtilizadoMB

FROM sys.dm_db_partition_stats P

INNER JOIN sys.tables T
    ON P.object_id = T.object_id

WHERE T.name IN
(
    'FACT_ATENCION',
    'DIM_TIEMPO',
    'DIM_RED',
    'DIM_ESTABLECIMIENTO',
    'DIM_UBICACION',
    'DIM_ACTIVIDAD'
)

GROUP BY T.name

ORDER BY EspacioUtilizadoMB DESC;
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

-- CONSULTA 03: Establecimientos con mayor volumen de consultas

SELECT TOP (20)
    T.Anio,
    T.Mes,
    U.Departamento,
    R.NombreRed,
    E.NombreEstablecimiento,
    A.Servicio,
    SUM(F.Cantidad) AS TotalConsultas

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

WHERE T.Anio = 2022
    AND T.Mes = 12
    AND A.Actividad = N'Consultas'

GROUP BY
    T.Anio,
    T.Mes,
    U.Departamento,
    R.NombreRed,
    E.NombreEstablecimiento,
    A.Servicio

ORDER BY
    TotalConsultas DESC,
    U.Departamento,
    R.NombreRed,
    E.NombreEstablecimiento,
    A.Servicio;
GO

-- CONSULTA 04: Evolucion historica de consultas medicas

SELECT
    T.Anio,
    T.Mes,
    U.Departamento,
    SUM(F.Cantidad) AS TotalConsultas

FROM dbo.FACT_ATENCION F

INNER JOIN dbo.DIM_TIEMPO T
    ON F.IdTiempo = T.IdTiempo

INNER JOIN dbo.DIM_UBICACION U
    ON F.IdUbicacion = U.IdUbicacion

INNER JOIN dbo.DIM_ACTIVIDAD A
    ON F.IdActividad = A.IdActividad

WHERE A.Actividad = N'Consultas'

GROUP BY
    T.Anio,
    T.Mes,
    U.Departamento

ORDER BY
    T.Anio,
    T.Mes,
    U.Departamento;
GO

-- CONSULTA 05: Recursos asistenciales registrados

SELECT
    T.Anio,
    T.Mes,
    U.Departamento,
    R.NombreRed,
    E.NombreEstablecimiento,
    U.Ubigeo,
    A.Servicio,
    A.Actividad,

    COUNT_BIG(*) AS RegistrosFuente,
    MIN(F.Cantidad) AS ValorMinimo,
    MAX(F.Cantidad) AS ValorMaximo,

    CASE
        WHEN COUNT_BIG(*) = 1
        THEN MAX(F.Cantidad)
        ELSE NULL
    END AS ValorSinAmbiguedad,

    CASE
        WHEN COUNT_BIG(*) = 1
        THEN 'REGISTRO UNICO'
        ELSE 'REQUIERE VALIDACION'
    END AS EstadoAgregacion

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

WHERE T.Anio = 2022
    AND T.Mes = 12
    AND A.Actividad IN
    (
        N'Nro.Medicos',
        N'Nro.Cons.Fisico',
        N'Nro.Cons.Funcio',
        N'Horas Prog.',
        N'Hras.Efec.(Eje)'
    )

GROUP BY
    T.Anio,
    T.Mes,
    U.Departamento,
    R.NombreRed,
    E.NombreEstablecimiento,
    U.Ubigeo,
    A.Servicio,
    A.Actividad

ORDER BY
    U.Departamento,
    R.NombreRed,
    E.NombreEstablecimiento,
    U.Ubigeo,
    A.Servicio,
    A.Actividad;
GO

-- Desactivar las estadisticas de rendimiento

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO