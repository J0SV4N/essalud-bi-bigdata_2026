USE DB_EsSalud_BI;
GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO

-- VISTA 01: Detalle integrado del Data Mart

CREATE OR ALTER VIEW dbo.VW_ATENCION_DETALLE
AS

SELECT
    F.IdAtencion,
    F.IdTiempo,
    F.IdRed,
    F.IdEstablecimiento,
    F.IdUbicacion,
    F.IdActividad,

    T.Fecha,
    T.Anio,
    T.Mes,
    T.NombreMes,
    T.Trimestre,
    T.Semestre,

    R.NombreRed,
    E.NombreEstablecimiento,

    U.Departamento,
    U.Provincia,
    U.Distrito,
    U.Ubigeo,

    A.GrupoActividad,
    A.Actividad,
    A.Servicio,
    A.AlertaCodificacion,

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
    ON F.IdActividad = A.IdActividad;
GO

-- VISTA 02: Consultas medicas registradas

CREATE OR ALTER VIEW dbo.VW_CONSULTAS_MEDICAS
AS

SELECT
    IdTiempo,
    IdRed,
    IdEstablecimiento,
    IdUbicacion,

    Fecha,
    Anio,
    Mes,
    NombreMes,

    NombreRed,
    NombreEstablecimiento,

    Departamento,
    Provincia,
    Distrito,
    Ubigeo,

    Servicio,

    SUM(Cantidad) AS TotalConsultas,

    COUNT_BIG(*) AS RegistrosFuente

FROM dbo.VW_ATENCION_DETALLE

WHERE Actividad = N'Consultas'
    AND AlertaCodificacion = 0

GROUP BY
    IdTiempo,
    IdRed,
    IdEstablecimiento,
    IdUbicacion,
    Fecha,
    Anio,
    Mes,
    NombreMes,
    NombreRed,
    NombreEstablecimiento,
    Departamento,
    Provincia,
    Distrito,
    Ubigeo,
    Servicio;
GO

-- VISTA 03: Recursos asistenciales registrados

CREATE OR ALTER VIEW dbo.VW_RECURSOS_ASISTENCIALES
AS

SELECT
    IdTiempo,
    IdRed,
    IdEstablecimiento,
    IdUbicacion,

    Fecha,
    Anio,
    Mes,

    NombreRed,
    NombreEstablecimiento,

    Departamento,
    Provincia,
    Distrito,
    Ubigeo,

    Servicio,
    Actividad,

    COUNT_BIG(*) AS RegistrosFuente,

    SUM(Cantidad) AS SumaRegistrada,

    MIN(Cantidad) AS ValorMinimo,

    MAX(Cantidad) AS ValorMaximo,

    CASE
        WHEN COUNT_BIG(*) = 1
        THEN MAX(Cantidad)
        ELSE NULL
    END AS ValorValidado,

    CASE
        WHEN COUNT_BIG(*) = 1
        THEN N'REGISTRO UNICO'
        ELSE N'REQUIERE VALIDACION'
    END AS EstadoAgregacion

FROM dbo.VW_ATENCION_DETALLE

WHERE Actividad IN
(
    N'Nro.Medicos',
    N'Nro.Cons.Fisico',
    N'Nro.Cons.Funcio',
    N'Horas Prog.',
    N'Hras.Efec.(Eje)'
)
AND AlertaCodificacion = 0

GROUP BY
    IdTiempo,
    IdRed,
    IdEstablecimiento,
    IdUbicacion,
    Fecha,
    Anio,
    Mes,
    NombreRed,
    NombreEstablecimiento,
    Departamento,
    Provincia,
    Distrito,
    Ubigeo,
    Servicio,
    Actividad;
GO

-- VISTA 04: Control de calidad de datos

CREATE OR ALTER VIEW dbo.VW_CALIDAD_DATOS
AS

SELECT
    IdTiempo,
    Anio,
    Mes,
    Departamento,
    NombreRed,
    Actividad,
    Servicio,

    COUNT_BIG(*) AS TotalRegistros,

    SUM(
        CAST(
            CASE
                WHEN AlertaCodificacion = 1
                THEN 1 ELSE 0
            END AS BIGINT
        )
    ) AS RegistrosConAlertaCodificacion,

    SUM(
        CAST(
            CASE
                WHEN Servicio = N'SIN SERVICIO ESPECIFICADO'
                THEN 1 ELSE 0
            END AS BIGINT
        )
    ) AS RegistrosSinServicio,

    SUM(
        CAST(
            CASE
                WHEN Cantidad IS NULL OR Cantidad <= 0
                THEN 1 ELSE 0
            END AS BIGINT
        )
    ) AS RegistrosCantidadInvalida

FROM dbo.VW_ATENCION_DETALLE

GROUP BY
    IdTiempo,
    Anio,
    Mes,
    Departamento,
    NombreRed,
    Actividad,
    Servicio;
GO

-- CONSULTA 01: Verificar vistas creadas

SELECT
    name AS NombreVista,
    create_date AS FechaCreacion,
    modify_date AS FechaModificacion

FROM sys.views

WHERE name IN
(
    'VW_ATENCION_DETALLE',
    'VW_CONSULTAS_MEDICAS',
    'VW_RECURSOS_ASISTENCIALES',
    'VW_CALIDAD_DATOS'
)

ORDER BY name;
GO

-- CONSULTA 02: Validar integridad

SELECT
    F.TotalRegistros AS RegistrosFact,
    V.TotalRegistros AS RegistrosVista,

    F.TotalRegistros - V.TotalRegistros
        AS Diferencia,

    CASE
        WHEN F.TotalRegistros = V.TotalRegistros
        AND V.TotalRegistros = V.AtencionesUnicas
        THEN 'VISTA CONSISTENTE'
        ELSE 'REQUIERE REVISION'
    END AS Estado

FROM
(
    SELECT COUNT_BIG(*) AS TotalRegistros
    FROM dbo.FACT_ATENCION
) F

CROSS JOIN
(
    SELECT
        COUNT_BIG(*) AS TotalRegistros,
        COUNT_BIG(DISTINCT IdAtencion) AS AtencionesUnicas
    FROM dbo.VW_ATENCION_DETALLE
) V;
GO

-- CONSULTA 03: Validar consultas medicas

SELECT
    O.TotalConsultas AS ConsultasOrigen,
    V.TotalConsultas AS ConsultasVista,

    O.TotalConsultas - V.TotalConsultas
        AS Diferencia

FROM
(
    SELECT SUM(Cantidad) AS TotalConsultas

    FROM dbo.FACT_ATENCION F

    INNER JOIN dbo.DIM_ACTIVIDAD A
        ON F.IdActividad = A.IdActividad

    WHERE A.Actividad = N'Consultas'
        AND A.AlertaCodificacion = 0
) O

CROSS JOIN
(
    SELECT SUM(TotalConsultas) AS TotalConsultas
    FROM dbo.VW_CONSULTAS_MEDICAS
) V;
GO

-- CONSULTA 04: Estado de agregacion de recursos

SELECT
    Actividad,

    COUNT_BIG(*) AS TotalCombinaciones,

    SUM(RegistrosFuente) AS RegistrosOriginales,

    COUNT_BIG(ValorValidado)
        AS CombinacionesConRegistroUnico,

    SUM(
        CAST(
            CASE
                WHEN ValorValidado IS NULL
                THEN 1 ELSE 0
            END AS BIGINT
        )
    ) AS CombinacionesPorValidar

FROM dbo.VW_RECURSOS_ASISTENCIALES

GROUP BY Actividad

ORDER BY Actividad;
GO

-- CONSULTA 05: Resumen de calidad de datos

SELECT
    SUM(TotalRegistros) AS TotalRegistros,

    SUM(RegistrosConAlertaCodificacion)
        AS AlertasCodificacion,

    SUM(RegistrosSinServicio)
        AS SinServicioEspecificado,

    SUM(RegistrosCantidadInvalida)
        AS CantidadesInvalidas

FROM dbo.VW_CALIDAD_DATOS;
GO

-- CONSULTA 06: Ranking de consultas registradas

SELECT TOP (20)
    Anio,
    Mes,
    Departamento,
    NombreRed,
    NombreEstablecimiento,
    Servicio,
    TotalConsultas,
    RegistrosFuente

FROM dbo.VW_CONSULTAS_MEDICAS

WHERE Anio = 2022
    AND Mes = 12

ORDER BY
    TotalConsultas DESC,
    IdRed,
    IdEstablecimiento,
    IdUbicacion,
    Servicio;
GO

-- CONSULTA 07: Recursos registrados

SELECT TOP (30)
    Anio,
    Mes,
    Departamento,
    NombreEstablecimiento,
    Servicio,
    Actividad,
    RegistrosFuente,
    ValorValidado,
    EstadoAgregacion

FROM dbo.VW_RECURSOS_ASISTENCIALES

WHERE Anio = 2022
    AND Mes = 12

ORDER BY
    Departamento,
    NombreRed,
    NombreEstablecimiento,
    Ubigeo,
    Servicio,
    Actividad;
GO