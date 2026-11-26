USE DB_EsSalud_BI;
GO

SET NOCOUNT ON;
GO

-- CONSULTA 01: Consistencia de consultorios por periodo

SELECT
    Anio,
    Mes,

    COUNT_BIG(*) AS TotalCombinaciones,

    COUNT_BIG(
        CASE
            WHEN ConsultoriosFisicos IS NOT NULL
            AND ConsultoriosFuncionales IS NOT NULL
            THEN 1
        END
    ) AS CombinacionesComparables,

    COUNT_BIG(
        CASE
            WHEN ConsultoriosFuncionales >
                 ConsultoriosFisicos
            THEN 1
        END
    ) AS FuncionalesMayoresFisicos,

    COUNT_BIG(
        CASE
            WHEN ConsultoriosFuncionales =
                 ConsultoriosFisicos
            THEN 1
        END
    ) AS ConsultoriosIguales,

    COUNT_BIG(
        CASE
            WHEN ConsultoriosFuncionales <
                 ConsultoriosFisicos
            THEN 1
        END
    ) AS FuncionalesMenoresFisicos,

    CAST(
        COUNT_BIG(
            CASE
                WHEN ConsultoriosFuncionales >
                     ConsultoriosFisicos
                THEN 1
            END
        ) * 100.0 /
        NULLIF(
            COUNT_BIG(
                CASE
                    WHEN ConsultoriosFisicos IS NOT NULL
                    AND ConsultoriosFuncionales IS NOT NULL
                    THEN 1
                END
            ), 0
        )
        AS DECIMAL(10, 2)
    ) AS PorcentajePorRevisar

FROM dbo.VW_INDICADORES_ASISTENCIALES

GROUP BY
    Anio,
    Mes

ORDER BY
    Anio,
    Mes;
GO

-- CONSULTA 02: Consistencia por servicio medico

SELECT
    Servicio,

    COUNT_BIG(*) AS TotalCombinaciones,

    COUNT_BIG(
        CASE
            WHEN ConsultoriosFisicos IS NOT NULL
            AND ConsultoriosFuncionales IS NOT NULL
            THEN 1
        END
    ) AS CombinacionesComparables,

    COUNT_BIG(
        CASE
            WHEN ConsultoriosFuncionales >
                 ConsultoriosFisicos
            THEN 1
        END
    ) AS CasosPorRevisar,

    MAX(OperatividadConsultoriosPct)
        AS OperatividadMaximaRegistrada

FROM dbo.VW_INDICADORES_ASISTENCIALES

GROUP BY Servicio

ORDER BY CasosPorRevisar DESC;
GO

-- CONSULTA 03: Trazabilidad de consultorios

SELECT
    PERIODO,
    SES_DESRED,
    SES_DESCAS,
    DEPARTAMENTO,
    DES_SER,
    DES_ACT,
    CANTIDAD

FROM dbo.STG_CONSULTA_EXTERNA

WHERE SES_DESCAS = N'EL BUEN SAMARITANO'

    AND PERIODO = N'201506'

    AND DES_ACT IN
    (
        N'Nro.Cons.Fisico',
        N'Nro.Cons.Funcio'
    )

ORDER BY
    DES_SER,
    DES_ACT;
GO

-- CONSULTA 04: Cumplimiento de horas programadas

SELECT
    Anio,
    Mes,

    COUNT_BIG(CumplimientoHorasPct)
        AS CombinacionesComparables,

    COUNT_BIG(
        CASE
            WHEN CumplimientoHorasPct < 100
            THEN 1
        END
    ) AS EjecucionMenorProgramacion,

    COUNT_BIG(
        CASE
            WHEN CumplimientoHorasPct = 100
            THEN 1
        END
    ) AS EjecucionIgualProgramacion,

    COUNT_BIG(
        CASE
            WHEN CumplimientoHorasPct > 100
            THEN 1
        END
    ) AS EjecucionMayorProgramacion,

    MAX(CumplimientoHorasPct)
        AS CumplimientoMaximoPct

FROM dbo.VW_INDICADORES_ASISTENCIALES

GROUP BY
    Anio,
    Mes

ORDER BY
    Anio,
    Mes;
GO

-- CONSULTA 05: Disponibilidad independiente

SELECT
    COUNT_BIG(*) AS TotalCombinaciones,

    COUNT_BIG(
        CASE
            WHEN TotalConsultas IS NOT NULL
            AND NumeroMedicos > 0
            THEN 1
        END
    ) AS IndicadorMedicosDisponible,

    COUNT_BIG(
        CASE
            WHEN TotalConsultas IS NOT NULL
            AND ConsultoriosFuncionales > 0
            THEN 1
        END
    ) AS IndicadorUsoConsultoriosDisponible,

    COUNT_BIG(
        CASE
            WHEN HorasProgramadas > 0
            AND HorasEjecutadas IS NOT NULL
            THEN 1
        END
    ) AS IndicadorHorasDisponible,

    COUNT_BIG(
        CASE
            WHEN ConsultoriosFisicos > 0
            AND ConsultoriosFuncionales >= 0
            AND ConsultoriosFuncionales <=
                ConsultoriosFisicos
            THEN 1
        END
    ) AS InfraestructuraConsistente,

    COUNT_BIG(
        CASE
            WHEN ConsultoriosFuncionales >
                 ConsultoriosFisicos
            THEN 1
        END
    ) AS InfraestructuraPorRevisar

FROM dbo.VW_INDICADORES_ASISTENCIALES;
GO

