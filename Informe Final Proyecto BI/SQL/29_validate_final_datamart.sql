USE DB_EsSalud_BI;
GO

SET NOCOUNT ON;
GO

-- CONSULTA 01: Inventario final de tablas

SELECT 'DIM_TIEMPO' AS Tabla,
       COUNT_BIG(*) AS TotalRegistros
FROM dbo.DIM_TIEMPO

UNION ALL

SELECT 'DIM_RED', COUNT_BIG(*)
FROM dbo.DIM_RED

UNION ALL

SELECT 'DIM_ESTABLECIMIENTO', COUNT_BIG(*)
FROM dbo.DIM_ESTABLECIMIENTO

UNION ALL

SELECT 'DIM_UBICACION', COUNT_BIG(*)
FROM dbo.DIM_UBICACION

UNION ALL

SELECT 'DIM_ACTIVIDAD', COUNT_BIG(*)
FROM dbo.DIM_ACTIVIDAD

UNION ALL

SELECT 'FACT_ATENCION', COUNT_BIG(*)
FROM dbo.FACT_ATENCION;
GO

-- CONSULTA 02: Inventario final de vistas

SELECT
    name AS NombreVista,
    create_date AS FechaCreacion,
    modify_date AS FechaModificacion

FROM sys.views

WHERE name LIKE 'VW[_]%'

ORDER BY name;
GO


-- CONSULTA 03: Integridad referencial

SELECT
    COUNT_BIG(*) AS TotalRegistros,

    COUNT_BIG(CASE
        WHEN T.IdTiempo IS NULL THEN 1
    END) AS SinTiempo,

    COUNT_BIG(CASE
        WHEN R.IdRed IS NULL THEN 1
    END) AS SinRed,

    COUNT_BIG(CASE
        WHEN E.IdEstablecimiento IS NULL THEN 1
    END) AS SinEstablecimiento,

    COUNT_BIG(CASE
        WHEN U.IdUbicacion IS NULL THEN 1
    END) AS SinUbicacion,

    COUNT_BIG(CASE
        WHEN A.IdActividad IS NULL THEN 1
    END) AS SinActividad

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
GO

-- CONSULTA 04: Trazabilidad de registros

SELECT
    'STAGING LIMPIA' AS Etapa,
    COUNT_BIG(*) AS TotalRegistros
FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA

UNION ALL

SELECT 'FACT_ATENCION', COUNT_BIG(*)
FROM dbo.FACT_ATENCION

UNION ALL

SELECT 'VISTA DETALLE', COUNT_BIG(*)
FROM dbo.VW_ATENCION_DETALLE

UNION ALL

SELECT 'BASE ASISTENCIAL', COUNT_BIG(*)
FROM dbo.VW_BASE_ASISTENCIAL

UNION ALL

SELECT 'INDICADORES ASISTENCIALES', COUNT_BIG(*)
FROM dbo.VW_INDICADORES_ASISTENCIALES

UNION ALL

SELECT 'EVOLUCION ASISTENCIAL', COUNT_BIG(*)
FROM dbo.VW_EVOLUCION_ASISTENCIAL

UNION ALL

SELECT 'PRIORIZACION ASISTENCIAL', COUNT_BIG(*)
FROM dbo.VW_PRIORIZACION_ASISTENCIAL;
GO

-- CONSULTA 05: Conservacion de consultas medicas

SELECT
    'FACT_ATENCION' AS Etapa,
    SUM(F.Cantidad) AS TotalConsultas

FROM dbo.FACT_ATENCION F

INNER JOIN dbo.DIM_ACTIVIDAD A
    ON F.IdActividad = A.IdActividad

WHERE A.Actividad = N'Consultas'

UNION ALL

SELECT
    'VISTA CONSULTAS MEDICAS',
    SUM(TotalConsultas)

FROM dbo.VW_CONSULTAS_MEDICAS

UNION ALL

SELECT
    'INDICADORES ASISTENCIALES',
    SUM(TotalConsultas)

FROM dbo.VW_INDICADORES_ASISTENCIALES

UNION ALL

SELECT
    'EVOLUCION ASISTENCIAL',
    SUM(ConsultasActuales)

FROM dbo.VW_EVOLUCION_ASISTENCIAL

UNION ALL

SELECT
    'PRIORIZACION ASISTENCIAL',
    SUM(ConsultasActuales)

FROM dbo.VW_PRIORIZACION_ASISTENCIAL;
GO

-- CONSULTA 06: Validacion de granularidad

SELECT
    IdTiempo,
    IdRed,
    IdEstablecimiento,
    IdUbicacion,
    Servicio,

    COUNT_BIG(*) AS TotalRegistros

FROM dbo.VW_PRIORIZACION_ASISTENCIAL

GROUP BY
    IdTiempo,
    IdRed,
    IdEstablecimiento,
    IdUbicacion,
    Servicio

HAVING COUNT_BIG(*) > 1;
GO

-- CONSULTA 07: Resumen nacional de prioridades

SELECT
    Anio,
    Mes,

    COUNT_BIG(*) AS TotalCombinaciones,

    COUNT_BIG(CASE
        WHEN PrioridadMedica = N'ALTA'
        THEN 1
    END) AS PrioridadAlta,

    COUNT_BIG(CASE
        WHEN PrioridadMedica = N'MEDIA'
        THEN 1
    END) AS PrioridadMedia,

    COUNT_BIG(CASE
        WHEN PrioridadMedica = N'BAJA'
        THEN 1
    END) AS PrioridadBaja,

    COUNT_BIG(CASE
        WHEN PrioridadMedica = N'SIN CLASIFICAR'
        THEN 1
    END) AS SinClasificar

FROM dbo.VW_PRIORIZACION_ASISTENCIAL

GROUP BY
    Anio,
    Mes

ORDER BY
    Anio,
    Mes;
GO

-- CONSULTA 08: Establecimientos prioritarios

SELECT
    Departamento,

    COUNT(DISTINCT IdEstablecimiento)
        AS EstablecimientosEvaluados,

    COUNT(DISTINCT CASE
        WHEN PrioridadMedica = N'ALTA'
        THEN IdEstablecimiento
    END) AS EstablecimientosPrioridadAlta,

    COUNT_BIG(CASE
        WHEN PrioridadMedica = N'ALTA'
        THEN 1
    END) AS CombinacionesPrioridadAlta,

    COUNT(DISTINCT CASE
        WHEN EstadoInfraestructura =
            N'EVALUAR CAPACIDAD OPERATIVA'
        THEN IdEstablecimiento
    END) AS EstablecimientosEvaluarInfraestructura

FROM dbo.VW_PRIORIZACION_ASISTENCIAL

WHERE Anio = 2022
    AND Mes = 12

GROUP BY Departamento

ORDER BY
    EstablecimientosPrioridadAlta DESC,
    EstablecimientosEvaluarInfraestructura DESC,
    Departamento;
GO

-- CONSULTA 09: Calidad final de datos

SELECT
    COUNT_BIG(*) AS TotalRegistros,

    COUNT_BIG(CASE
        WHEN A.AlertaCodificacion = 1
        THEN 1
    END) AS AlertasCodificacion,

    COUNT_BIG(CASE
        WHEN A.Servicio =
            N'SIN SERVICIO ESPECIFICADO'
        THEN 1
    END) AS SinServicioEspecificado,

    COUNT_BIG(CASE
        WHEN F.Cantidad <= 0
        THEN 1
    END) AS CantidadesInvalidas,

    COUNT_BIG(CASE
        WHEN F.NumeroRegistros <> 1
        THEN 1
    END) AS RegistrosFuenteInvalidos

FROM dbo.FACT_ATENCION F

INNER JOIN dbo.DIM_ACTIVIDAD A
    ON F.IdActividad = A.IdActividad;
GO

-- CONSULTA 10: Diagnostico final

DECLARE @Staging BIGINT;
DECLARE @Fact BIGINT;
DECLARE @Indicadores BIGINT;
DECLARE @Evolucion BIGINT;
DECLARE @Priorizacion BIGINT;
DECLARE @PuntajesInvalidos BIGINT;
DECLARE @RelacionesFaltantes BIGINT;
DECLARE @Duplicados BIGINT;
DECLARE @ConsultasFact BIGINT;
DECLARE @ConsultasFinal BIGINT;

SELECT @Staging = COUNT_BIG(*)
FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA;

SELECT @Fact = COUNT_BIG(*)
FROM dbo.FACT_ATENCION;

SELECT @Indicadores = COUNT_BIG(*)
FROM dbo.VW_INDICADORES_ASISTENCIALES;

SELECT @Evolucion = COUNT_BIG(*)
FROM dbo.VW_EVOLUCION_ASISTENCIAL;

SELECT @Priorizacion = COUNT_BIG(*)
FROM dbo.VW_PRIORIZACION_ASISTENCIAL;

SELECT @PuntajesInvalidos = COUNT_BIG(*)
FROM dbo.VW_PRIORIZACION_ASISTENCIAL
WHERE PuntajePrioridadMedica < 0
   OR PuntajePrioridadMedica > 100;

SELECT @RelacionesFaltantes = COUNT_BIG(*)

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
    ON F.IdActividad = A.IdActividad

WHERE T.IdTiempo IS NULL
   OR R.IdRed IS NULL
   OR E.IdEstablecimiento IS NULL
   OR U.IdUbicacion IS NULL
   OR A.IdActividad IS NULL;

SELECT @Duplicados = COUNT_BIG(*)
FROM
(
    SELECT
        IdTiempo,
        IdRed,
        IdEstablecimiento,
        IdUbicacion,
        Servicio

    FROM dbo.VW_PRIORIZACION_ASISTENCIAL

    GROUP BY
        IdTiempo,
        IdRed,
        IdEstablecimiento,
        IdUbicacion,
        Servicio

    HAVING COUNT_BIG(*) > 1
) D;

SELECT @ConsultasFact = SUM(F.Cantidad)
FROM dbo.FACT_ATENCION F
INNER JOIN dbo.DIM_ACTIVIDAD A
    ON F.IdActividad = A.IdActividad
WHERE A.Actividad = N'Consultas';

SELECT @ConsultasFinal = SUM(ConsultasActuales)
FROM dbo.VW_PRIORIZACION_ASISTENCIAL;

SELECT
    DB_NAME() AS BaseDatos,

    @Staging AS RegistrosStaging,
    @Fact AS RegistrosFact,

    @Indicadores AS RegistrosIndicadores,
    @Evolucion AS RegistrosEvolucion,
    @Priorizacion AS RegistrosPriorizacion,

    @PuntajesInvalidos AS PuntajesInvalidos,
    @RelacionesFaltantes AS RelacionesFaltantes,
    @Duplicados AS CombinacionesDuplicadas,

    @ConsultasFact AS ConsultasOrigen,
    @ConsultasFinal AS ConsultasDestino,

    CASE
        WHEN @Staging > 0
         AND @Staging = @Fact
         AND @Indicadores > 0
         AND @Indicadores = @Evolucion
         AND @Evolucion = @Priorizacion
         AND @PuntajesInvalidos = 0
         AND @RelacionesFaltantes = 0
         AND @Duplicados = 0
         AND @ConsultasFact = @ConsultasFinal

        THEN N'DATAMART VALIDADO CORRECTAMENTE'

        ELSE N'REVISAR INCONSISTENCIAS'

    END AS EstadoFinal,

    SYSDATETIME() AS FechaValidacion;
GO