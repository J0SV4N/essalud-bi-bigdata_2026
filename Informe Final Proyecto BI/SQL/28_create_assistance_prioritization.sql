USE DB_EsSalud_BI;
GO

CREATE OR ALTER VIEW dbo.VW_PRIORIZACION_ASISTENCIAL
AS

WITH Base AS
(
    SELECT
        E.*,

        -- Validacion para el puntaje medico

        CASE
            WHEN ConsultasActuales IS NULL
                THEN 0

            WHEN ConsultasAnteriores IS NULL
                THEN 0

            WHEN ConsultasAnteriores < 100
                THEN 0

            WHEN MedicosActuales IS NULL
                OR MedicosActuales <= 0
                THEN 0

            WHEN MedicosAnteriores IS NULL
                OR MedicosAnteriores <= 0
                THEN 0

            WHEN ConsultasPorMedicoActual IS NULL
                THEN 0

            -- Alerta provisional de valor atipico

            WHEN MedicosAnteriores >=
                 MedicosActuales * 10.0
                THEN 0

            WHEN MedicosActuales >=
                 MedicosAnteriores * 10.0
                THEN 0

            ELSE 1

        END AS ElegiblePuntajeMedico

    FROM dbo.VW_EVOLUCION_ASISTENCIAL E
),

Normalizacion AS
(
    SELECT
        IdTiempo,
        IdRed,
        IdEstablecimiento,
        IdUbicacion,
        Servicio,

        COUNT_BIG(*) OVER
        (
            PARTITION BY IdTiempo, Servicio
        ) AS TotalComparables,

        PERCENT_RANK() OVER
        (
            PARTITION BY IdTiempo, Servicio
            ORDER BY ConsultasPorMedicoActual
        ) * 100 AS PuntajeCargaMedica,

        PERCENT_RANK() OVER
        (
            PARTITION BY IdTiempo, Servicio
            ORDER BY ConsultasActuales
        ) * 100 AS PuntajeDemanda,

        PERCENT_RANK() OVER
        (
            PARTITION BY IdTiempo, Servicio
            ORDER BY CrecimientoConsultasPct
        ) * 100 AS PuntajeCrecimiento

    FROM Base

    WHERE ElegiblePuntajeMedico = 1
),

Puntuacion AS
(
    SELECT
        B.*,

        N.TotalComparables,

        CAST(N.PuntajeCargaMedica
            AS DECIMAL(10,2))
            AS PuntajeCargaMedica,

        CAST(N.PuntajeDemanda
            AS DECIMAL(10,2))
            AS PuntajeDemanda,

        CAST(N.PuntajeCrecimiento
            AS DECIMAL(10,2))
            AS PuntajeCrecimiento,

        CASE
            WHEN N.TotalComparables >= 10
            THEN CAST(
                  N.PuntajeCargaMedica * 0.50
                + N.PuntajeDemanda * 0.30
                + N.PuntajeCrecimiento * 0.20
                AS DECIMAL(10,2)
            )
            ELSE NULL

        END AS PuntajePrioridadMedica

    FROM Base B

    LEFT JOIN Normalizacion N

        ON B.IdTiempo = N.IdTiempo

        AND B.IdRed = N.IdRed

        AND B.IdEstablecimiento =
            N.IdEstablecimiento

        AND B.IdUbicacion = N.IdUbicacion

        AND B.Servicio = N.Servicio
)

SELECT
    P.*,

    -- Clasificacion de prioridad medica

    CASE
        WHEN PuntajePrioridadMedica IS NULL
            THEN N'SIN CLASIFICAR'

        WHEN PuntajePrioridadMedica >= 75
            THEN N'ALTA'

        WHEN PuntajePrioridadMedica >= 45
            THEN N'MEDIA'

        ELSE N'BAJA'

    END AS PrioridadMedica,

    -- Clasificacion independiente de infraestructura

    CASE
        WHEN ConsultoriosFisicos IS NULL
            OR ConsultoriosFuncionales IS NULL
            THEN N'INFORMACION INSUFICIENTE'

        WHEN ConsultoriosFisicos <= 0
            OR ConsultoriosFuncionales < 0
            THEN N'REVISAR CONSISTENCIA'

        WHEN ConsultoriosFuncionales >
             ConsultoriosFisicos
            THEN N'REVISAR CONSISTENCIA'

        WHEN BrechaConsultorios > 0
            THEN N'EVALUAR CAPACIDAD OPERATIVA'

        ELSE N'SIN BRECHA REGISTRADA'

    END AS EstadoInfraestructura,

    -- Recomendacion preliminar

    CASE
        WHEN PuntajePrioridadMedica IS NULL
            THEN N'VALIDAR INFORMACION'

        WHEN PuntajePrioridadMedica >= 75
            THEN N'EVALUAR REFUERZO MEDICO'

        WHEN PuntajePrioridadMedica >= 45
            THEN N'MONITOREAR CARGA ASISTENCIAL'

        ELSE N'SEGUIMIENTO REGULAR'

    END AS RecomendacionMedica

FROM Puntuacion P;
GO

SELECT
    name AS NombreVista,
    create_date AS FechaCreacion,
    modify_date AS FechaModificacion
FROM sys.views
WHERE name = 'VW_PRIORIZACION_ASISTENCIAL';
GO

SELECT
    (
        SELECT COUNT_BIG(*)
        FROM dbo.VW_EVOLUCION_ASISTENCIAL
    ) AS RegistrosOrigen,

    (
        SELECT COUNT_BIG(*)
        FROM dbo.VW_PRIORIZACION_ASISTENCIAL
    ) AS RegistrosDestino,

    (
        SELECT COUNT_BIG(*)
        FROM dbo.VW_PRIORIZACION_ASISTENCIAL
    )
    -
    (
        SELECT COUNT_BIG(*)
        FROM dbo.VW_EVOLUCION_ASISTENCIAL
    ) AS Diferencia;
GO

SELECT
    PrioridadMedica,

    COUNT_BIG(*) AS TotalCombinaciones,

    CAST(
        COUNT_BIG(*) * 100.0 /
        SUM(COUNT_BIG(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS Porcentaje

FROM dbo.VW_PRIORIZACION_ASISTENCIAL

WHERE Anio = 2022
    AND Mes = 12

GROUP BY PrioridadMedica

ORDER BY TotalCombinaciones DESC;
GO

SELECT TOP (20)

    Anio,
    Mes,
    Departamento,
    NombreRed,
    NombreEstablecimiento,
    Servicio,

    ConsultasActuales,
    MedicosActuales,
    ConsultasPorMedicoActual,
    CrecimientoConsultasPct,

    PuntajeCargaMedica,
    PuntajeDemanda,
    PuntajeCrecimiento,
    PuntajePrioridadMedica,

    PrioridadMedica,
    RecomendacionMedica

FROM dbo.VW_PRIORIZACION_ASISTENCIAL

WHERE Anio = 2022

    AND Mes = 12

    AND PrioridadMedica = N'ALTA'

ORDER BY
    PuntajePrioridadMedica DESC,
    IdEstablecimiento,
    IdUbicacion,
    Servicio;
GO

SELECT TOP (20)

    Anio,
    Mes,
    Departamento,
    NombreRed,
    NombreEstablecimiento,
    Servicio,

    ConsultasActuales,
    ConsultoriosFisicos,
    ConsultoriosFuncionales,
    BrechaConsultorios,
    OperatividadConsultoriosPct,

    EstadoInfraestructura

FROM dbo.VW_PRIORIZACION_ASISTENCIAL

WHERE Anio = 2022

    AND Mes = 12

    AND EstadoInfraestructura =
        N'EVALUAR CAPACIDAD OPERATIVA'

ORDER BY
    BrechaConsultorios DESC,
    ConsultasActuales DESC,
    IdEstablecimiento,
    IdUbicacion,
    Servicio;
GO

SELECT
    Anio,
    Mes,
    Departamento,
    NombreEstablecimiento,
    Servicio,

    ConsultasAnteriores,
    ConsultasActuales,

    MedicosAnteriores,
    MedicosActuales,

    ElegiblePuntajeMedico,
    PuntajePrioridadMedica,
    PrioridadMedica,
    RecomendacionMedica

FROM dbo.VW_PRIORIZACION_ASISTENCIAL

WHERE NombreEstablecimiento = N'EL ALTO'

    AND Anio = 2022

    AND Mes = 12

    AND Servicio = N'Medicina';
GO

SELECT

    COUNT_BIG(*) AS TotalCombinaciones,

    COUNT_BIG(PuntajePrioridadMedica)
        AS CombinacionesClasificadas,

    COUNT_BIG(*) -
    COUNT_BIG(PuntajePrioridadMedica)
        AS CombinacionesSinClasificar,

    MIN(PuntajePrioridadMedica)
        AS PuntajeMinimo,

    MAX(PuntajePrioridadMedica)
        AS PuntajeMaximo,

    COUNT_BIG(
        CASE
            WHEN PuntajePrioridadMedica < 0
                OR PuntajePrioridadMedica > 100
            THEN 1
        END
    ) AS PuntajesInvalidos

FROM dbo.VW_PRIORIZACION_ASISTENCIAL;
GO