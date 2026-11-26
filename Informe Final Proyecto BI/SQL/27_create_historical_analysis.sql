USE DB_EsSalud_BI;
GO

CREATE OR ALTER VIEW dbo.VW_EVOLUCION_ASISTENCIAL
AS

SELECT
    A.IdTiempo,
    A.IdRed,
    A.IdEstablecimiento,
    A.IdUbicacion,

    A.Anio,
    A.Mes,
    A.Departamento,
    A.NombreRed,
    A.NombreEstablecimiento,
    A.Servicio,

    -- Consultas registradas

    A.TotalConsultas AS ConsultasActuales,

    B.TotalConsultas AS ConsultasAnteriores,

    A.TotalConsultas - B.TotalConsultas
        AS VariacionConsultas,

    -- Crecimiento porcentual interanual

    CAST(
        (A.TotalConsultas - B.TotalConsultas)
        * 100.0 /
        NULLIF(B.TotalConsultas, 0)
        AS DECIMAL(19, 2)
    ) AS CrecimientoConsultasPct,

    -- Recursos medicos

    A.NumeroMedicos AS MedicosActuales,

    B.NumeroMedicos AS MedicosAnteriores,

    A.NumeroMedicos - B.NumeroMedicos
        AS VariacionMedicos,

    -- Carga asistencial

    A.ConsultasPorMedico
        AS ConsultasPorMedicoActual,

    B.ConsultasPorMedico
        AS ConsultasPorMedicoAnterior,

    A.ConsultasPorMedico -
    B.ConsultasPorMedico
        AS VariacionCargaMedica,

    -- Recursos de infraestructura

    A.ConsultoriosFisicos,

    A.ConsultoriosFuncionales,

    A.BrechaConsultorios,

    A.OperatividadConsultoriosPct,

    A.CumplimientoHorasPct,

    A.EstadoIndicador,

    -- Clasificacion de la evolucion

    CASE

        WHEN A.TotalConsultas IS NULL
            THEN N'SIN INFORMACION ACTUAL'

        WHEN B.TotalConsultas IS NULL
            THEN N'SIN HISTORIAL COMPARABLE'

        WHEN B.TotalConsultas = 0
            THEN N'BASE ANTERIOR CERO'

        WHEN A.TotalConsultas >
             B.TotalConsultas
            THEN N'CRECIMIENTO'

        WHEN A.TotalConsultas <
             B.TotalConsultas
            THEN N'DISMINUCION'

        ELSE N'SIN VARIACION'

    END AS EstadoEvolucion

FROM dbo.VW_INDICADORES_ASISTENCIALES A

LEFT JOIN dbo.VW_INDICADORES_ASISTENCIALES B

    ON A.IdRed = B.IdRed

    AND A.IdEstablecimiento =
        B.IdEstablecimiento

    AND A.IdUbicacion = B.IdUbicacion

    AND A.Servicio = B.Servicio

    AND A.Anio = B.Anio + 1

    AND A.Mes = B.Mes;
GO

-- CONSULTA 01: Verificar vista creada

SELECT
    name AS NombreVista,
    create_date AS FechaCreacion,
    modify_date AS FechaModificacion

FROM sys.views

WHERE name = 'VW_EVOLUCION_ASISTENCIAL';
GO

-- CONSULTA 02: Integridad de la vista historica

SELECT

    (
        SELECT COUNT_BIG(*)
        FROM dbo.VW_INDICADORES_ASISTENCIALES
    ) AS RegistrosOrigen,

    (
        SELECT COUNT_BIG(*)
        FROM dbo.VW_EVOLUCION_ASISTENCIAL
    ) AS RegistrosDestino,

    (
        SELECT COUNT_BIG(*)
        FROM dbo.VW_EVOLUCION_ASISTENCIAL
    )
    -
    (
        SELECT COUNT_BIG(*)
        FROM dbo.VW_INDICADORES_ASISTENCIALES
    ) AS Diferencia;
GO

-- CONSULTA 03: Distribucion de estados

SELECT
    EstadoEvolucion,

    COUNT_BIG(*) AS TotalCombinaciones,

    CAST(
        COUNT_BIG(*) * 100.0 /
        (
            SELECT COUNT_BIG(*)
            FROM dbo.VW_EVOLUCION_ASISTENCIAL
        )
        AS DECIMAL(10, 2)
    ) AS Porcentaje

FROM dbo.VW_EVOLUCION_ASISTENCIAL

GROUP BY EstadoEvolucion

ORDER BY TotalCombinaciones DESC;
GO

-- CONSULTA 04: Evolucion departamental
-- Solo combinaciones comparables

SELECT
    Anio,
    Mes,
    Departamento,

    COUNT_BIG(*) AS CombinacionesComparables,

    SUM(ConsultasActuales)
        AS ConsultasActuales,

    SUM(ConsultasAnteriores)
        AS ConsultasAnteriores,

    SUM(ConsultasActuales) -
    SUM(ConsultasAnteriores)
        AS VariacionConsultas,

    CAST(
        (
            SUM(ConsultasActuales) -
            SUM(ConsultasAnteriores)
        ) * 100.0 /
        NULLIF(SUM(ConsultasAnteriores), 0)
        AS DECIMAL(19, 2)
    ) AS CrecimientoPct

FROM dbo.VW_EVOLUCION_ASISTENCIAL

WHERE Anio = 2022

    AND Mes = 12

    AND ConsultasActuales IS NOT NULL

    AND ConsultasAnteriores > 0

GROUP BY
    Anio,
    Mes,
    Departamento

ORDER BY CrecimientoPct DESC;
GO

-- CONSULTA 05: Mayor crecimiento de consultas

SELECT TOP (20)
    Anio,
    Mes,
    Departamento,
    NombreRed,
    NombreEstablecimiento,
    Servicio,

    ConsultasAnteriores,
    ConsultasActuales,
    VariacionConsultas,
    CrecimientoConsultasPct

FROM dbo.VW_EVOLUCION_ASISTENCIAL

WHERE Anio = 2022

    AND Mes = 12

    AND EstadoEvolucion = N'CRECIMIENTO'

    AND ConsultasAnteriores >= 100

ORDER BY
    CrecimientoConsultasPct DESC,
    VariacionConsultas DESC,
    IdEstablecimiento,
    IdUbicacion,
    Servicio;
GO

-- CONSULTA 06: Posible presion asistencial

SELECT TOP (20)
    Anio,
    Mes,
    Departamento,
    NombreRed,
    NombreEstablecimiento,
    Servicio,

    ConsultasAnteriores,
    ConsultasActuales,
    CrecimientoConsultasPct,

    MedicosAnteriores,
    MedicosActuales,
    VariacionMedicos,

    ConsultasPorMedicoAnterior,
    ConsultasPorMedicoActual,
    VariacionCargaMedica,

    N'EVALUAR REFUERZO MEDICO'
        AS RecomendacionPreliminar

FROM dbo.VW_EVOLUCION_ASISTENCIAL

WHERE Anio = 2022

    AND Mes = 12

    AND ConsultasAnteriores >= 100

    AND VariacionConsultas > 0

    AND MedicosActuales > 0

    AND MedicosAnteriores > 0

    AND VariacionMedicos <= 0

    AND VariacionCargaMedica > 0

ORDER BY
    VariacionCargaMedica DESC,
    IdEstablecimiento,
    IdUbicacion,
    Servicio;
GO