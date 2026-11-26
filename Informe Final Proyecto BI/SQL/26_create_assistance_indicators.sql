USE DB_EsSalud_BI;
GO

SET NOCOUNT ON;
GO

-- VISTA 01: Integracion de consultas y recursos

CREATE OR ALTER VIEW dbo.VW_BASE_ASISTENCIAL
AS

WITH Recursos AS
(
    SELECT
        IdTiempo,
        IdRed,
        IdEstablecimiento,
        IdUbicacion,
        Servicio,

        MAX(CASE
            WHEN Actividad = N'Nro.Medicos'
            THEN ValorValidado
        END) AS NumeroMedicos,

        MAX(CASE
            WHEN Actividad = N'Nro.Cons.Fisico'
            THEN ValorValidado
        END) AS ConsultoriosFisicos,

        MAX(CASE
            WHEN Actividad = N'Nro.Cons.Funcio'
            THEN ValorValidado
        END) AS ConsultoriosFuncionales,

        MAX(CASE
            WHEN Actividad = N'Horas Prog.'
            THEN ValorValidado
        END) AS HorasProgramadas,

        MAX(CASE
            WHEN Actividad = N'Hras.Efec.(Eje)'
            THEN ValorValidado
        END) AS HorasEjecutadas,

        SUM(CASE
            WHEN ValorValidado IS NULL
            THEN 1 ELSE 0
        END) AS RecursosAmbiguos

    FROM dbo.VW_RECURSOS_ASISTENCIALES

    GROUP BY
        IdTiempo,
        IdRed,
        IdEstablecimiento,
        IdUbicacion,
        Servicio
),

Claves AS
(
    SELECT
        IdTiempo,
        IdRed,
        IdEstablecimiento,
        IdUbicacion,
        Servicio
    FROM dbo.VW_CONSULTAS_MEDICAS

    UNION

    SELECT
        IdTiempo,
        IdRed,
        IdEstablecimiento,
        IdUbicacion,
        Servicio
    FROM Recursos
)

SELECT
    K.IdTiempo,
    K.IdRed,
    K.IdEstablecimiento,
    K.IdUbicacion,

    T.Fecha,
    T.Anio,
    T.Mes,
    T.NombreMes,

    R.NombreRed,
    E.NombreEstablecimiento,

    U.Departamento,
    U.Provincia,
    U.Distrito,
    U.Ubigeo,

    K.Servicio,

    C.TotalConsultas,
    C.RegistrosFuente AS RegistrosConsultas,

    RE.NumeroMedicos,
    RE.ConsultoriosFisicos,
    RE.ConsultoriosFuncionales,
    RE.HorasProgramadas,
    RE.HorasEjecutadas,

    ISNULL(RE.RecursosAmbiguos, 0)
        AS RecursosAmbiguos

FROM Claves K

INNER JOIN dbo.DIM_TIEMPO T
    ON K.IdTiempo = T.IdTiempo

INNER JOIN dbo.DIM_RED R
    ON K.IdRed = R.IdRed

INNER JOIN dbo.DIM_ESTABLECIMIENTO E
    ON K.IdEstablecimiento = E.IdEstablecimiento

INNER JOIN dbo.DIM_UBICACION U
    ON K.IdUbicacion = U.IdUbicacion

LEFT JOIN dbo.VW_CONSULTAS_MEDICAS C
    ON K.IdTiempo = C.IdTiempo
    AND K.IdRed = C.IdRed
    AND K.IdEstablecimiento = C.IdEstablecimiento
    AND K.IdUbicacion = C.IdUbicacion
    AND K.Servicio = C.Servicio

LEFT JOIN Recursos RE
    ON K.IdTiempo = RE.IdTiempo
    AND K.IdRed = RE.IdRed
    AND K.IdEstablecimiento = RE.IdEstablecimiento
    AND K.IdUbicacion = RE.IdUbicacion
    AND K.Servicio = RE.Servicio;
GO

-- VISTA 02: Indicadores asistenciales

CREATE OR ALTER VIEW dbo.VW_INDICADORES_ASISTENCIALES
AS

SELECT
    B.*,

    -- INDICADOR 01: Consultas por medico

    CAST(
        TotalConsultas * 1.0 /
        NULLIF(NumeroMedicos, 0)
        AS DECIMAL(19, 2)
    ) AS ConsultasPorMedico,

    -- INDICADOR 02: Consultas por consultorio

    CAST(
        TotalConsultas * 1.0 /
        NULLIF(ConsultoriosFuncionales, 0)
        AS DECIMAL(19, 2)
    ) AS ConsultasPorConsultorio,

    -- INDICADOR 03: Cumplimiento de horas

    CAST(
        HorasEjecutadas * 100.0 /
        NULLIF(HorasProgramadas, 0)
        AS DECIMAL(19, 2)
    ) AS CumplimientoHorasPct,

    -- INDICADOR 04: Brecha de consultorios

    ConsultoriosFisicos - ConsultoriosFuncionales
        AS BrechaConsultorios,

    -- INDICADOR 05: Operatividad de consultorios

    CAST(
        ConsultoriosFuncionales * 100.0 /
        NULLIF(ConsultoriosFisicos, 0)
        AS DECIMAL(19, 2)
    ) AS OperatividadConsultoriosPct,

    -- Control de calidad del indicador

    CASE
        WHEN RecursosAmbiguos > 0
            THEN N'RECURSOS POR VALIDAR'

        WHEN ConsultoriosFuncionales >
             ConsultoriosFisicos
            THEN N'REVISAR CONSISTENCIA'

        WHEN TotalConsultas IS NULL
            OR NumeroMedicos IS NULL
            OR ConsultoriosFisicos IS NULL
            OR ConsultoriosFuncionales IS NULL
            OR HorasProgramadas IS NULL
            OR HorasEjecutadas IS NULL
            THEN N'INFORMACION INCOMPLETA'

        WHEN NumeroMedicos <= 0
            OR ConsultoriosFisicos <= 0
            OR ConsultoriosFuncionales <= 0
            OR HorasProgramadas <= 0
            THEN N'REVISAR DENOMINADORES'

        ELSE N'INFORMACION UTILIZABLE'

    END AS EstadoIndicador

FROM dbo.VW_BASE_ASISTENCIAL B;
GO

-- CONSULTA 01: Inventario de vistas

SELECT
    name AS NombreVista,
    create_date AS FechaCreacion

FROM sys.views

WHERE name IN
(
    'VW_BASE_ASISTENCIAL',
    'VW_INDICADORES_ASISTENCIALES'
)

ORDER BY name;
GO

-- CONSULTA 02: Integridad de consultas

SELECT
    O.TotalConsultas AS ConsultasOrigen,

    D.TotalConsultas AS ConsultasDestino,

    O.TotalConsultas - D.TotalConsultas
        AS Diferencia

FROM
(
    SELECT SUM(TotalConsultas) AS TotalConsultas
    FROM dbo.VW_CONSULTAS_MEDICAS
) O

CROSS JOIN
(
    SELECT SUM(TotalConsultas) AS TotalConsultas
    FROM dbo.VW_INDICADORES_ASISTENCIALES
) D;
GO

-- CONSULTA 03: Detectar multiplicacion de filas

SELECT
    IdTiempo,
    IdRed,
    IdEstablecimiento,
    IdUbicacion,
    Servicio,

    COUNT_BIG(*) AS TotalRegistros

FROM dbo.VW_INDICADORES_ASISTENCIALES

GROUP BY
    IdTiempo,
    IdRed,
    IdEstablecimiento,
    IdUbicacion,
    Servicio

HAVING COUNT_BIG(*) > 1;
GO

-- CONSULTA 04: Cobertura de indicadores

SELECT
    COUNT_BIG(*) AS TotalCombinaciones,

    COUNT_BIG(ConsultasPorMedico)
        AS ConIndicadorMedicos,

    COUNT_BIG(ConsultasPorConsultorio)
        AS ConIndicadorConsultorios,

    COUNT_BIG(CumplimientoHorasPct)
        AS ConIndicadorHoras,

    COUNT_BIG(BrechaConsultorios)
        AS ConIndicadorBrecha,

    COUNT_BIG(OperatividadConsultoriosPct)
        AS ConIndicadorOperatividad

FROM dbo.VW_INDICADORES_ASISTENCIALES;
GO

-- CONSULTA 05: Calidad de los indicadores

SELECT
    EstadoIndicador,

    COUNT_BIG(*) AS TotalCombinaciones,

    CAST(
        COUNT_BIG(*) * 100.0 /
        SUM(COUNT_BIG(*)) OVER()
        AS DECIMAL(10, 2)
    ) AS Porcentaje

FROM dbo.VW_INDICADORES_ASISTENCIALES

GROUP BY EstadoIndicador

ORDER BY TotalCombinaciones DESC;
GO

-- CONSULTA 06: Presion asistencial relativa

SELECT TOP (20)
    Anio,
    Mes,
    Departamento,
    NombreRed,
    NombreEstablecimiento,
    Servicio,

    TotalConsultas,
    NumeroMedicos,
    ConsultasPorMedico,

    EstadoIndicador

FROM dbo.VW_INDICADORES_ASISTENCIALES

WHERE Anio = 2022
    AND Mes = 12
    AND Servicio = N'Medicina'
    AND ConsultasPorMedico IS NOT NULL

ORDER BY
    ConsultasPorMedico DESC,
    IdEstablecimiento,
    IdUbicacion;
GO

-- CONSULTA 07: Brechas de consultorios

SELECT TOP (20)
    Anio,
    Mes,
    Departamento,
    NombreRed,
    NombreEstablecimiento,
    Servicio,

    ConsultoriosFisicos,
    ConsultoriosFuncionales,
    BrechaConsultorios,
    OperatividadConsultoriosPct,

    EstadoIndicador

FROM dbo.VW_INDICADORES_ASISTENCIALES

WHERE Anio = 2022
    AND Mes = 12
    AND BrechaConsultorios > 0

ORDER BY
    BrechaConsultorios DESC,
    IdEstablecimiento,
    IdUbicacion,
    Servicio;
GO

-- CONSULTA 08: Alertas de consistencia

SELECT
    Anio,
    Mes,
    Departamento,
    NombreEstablecimiento,
    Servicio,

    ConsultoriosFisicos,
    ConsultoriosFuncionales,
    HorasProgramadas,
    HorasEjecutadas,

    OperatividadConsultoriosPct,
    CumplimientoHorasPct

FROM dbo.VW_INDICADORES_ASISTENCIALES

WHERE ConsultoriosFuncionales > ConsultoriosFisicos
    OR HorasEjecutadas > HorasProgramadas

ORDER BY
    Anio,
    Mes,
    Departamento,
    NombreEstablecimiento;
GO
