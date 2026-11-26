-- PROCEDIMIENTO N° 1 - VALIDACION DEL DATA MART

USE DB_EsSalud_BI;
GO

CREATE OR ALTER PROCEDURE dbo.SP_VALIDAR_DATAMART
AS
BEGIN

    SET NOCOUNT ON;

    DECLARE @Origen BIGINT;
    DECLARE @Destino BIGINT;
    DECLARE @Huerfanos BIGINT;

    SELECT @Origen = COUNT_BIG(*)
    FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA;

    SELECT @Destino = COUNT_BIG(*)
    FROM dbo.FACT_ATENCION;

    SELECT @Huerfanos = COUNT_BIG(*)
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

    SELECT
        @Origen AS RegistrosOrigen,
        @Destino AS RegistrosDestino,
        @Origen - @Destino AS Diferencia,
        @Huerfanos AS RegistrosHuerfanos,

        CASE
            WHEN @Origen = @Destino
                 AND @Destino > 0
                 AND @Huerfanos = 0
            THEN 'DATAMART CONSISTENTE'
            ELSE 'REQUIERE REVISION'
        END AS Estado;

END;
GO

-- PROCEDIMIENTO N° 2 - CONSULTAS MEDICAS POR PERIODO

CREATE OR ALTER PROCEDURE dbo.SP_CONSULTAS_POR_PERIODO

    @Anio SMALLINT,
    @Mes TINYINT = NULL,
    @Departamento NVARCHAR(255) = NULL

AS
BEGIN

    SET NOCOUNT ON;

    IF @Anio IS NULL OR @Anio NOT BETWEEN 2015 AND 2022
    BEGIN
        THROW 50030, 'Anio fuera del rango disponible.', 1;
    END;

    IF @Mes IS NOT NULL AND @Mes NOT IN (6, 12)
    BEGIN
        THROW 50031, 'Solo existen datos de junio y diciembre.', 1;
    END;

    SELECT
        T.Anio,
        T.Mes,
        U.Departamento,
        R.NombreRed,
        E.NombreEstablecimiento,
        A.Servicio,

        SUM(F.Cantidad) AS TotalConsultas,
        COUNT_BIG(*) AS RegistrosFuente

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

    WHERE A.Actividad = N'Consultas'
      AND T.Anio = @Anio
      AND (@Mes IS NULL OR T.Mes = @Mes)
      AND (
          @Departamento IS NULL
          OR U.Departamento = @Departamento
      )

    GROUP BY
        T.Anio,
        T.Mes,
        U.Departamento,
        R.NombreRed,
        E.NombreEstablecimiento,
        A.Servicio

    ORDER BY TotalConsultas DESC;

END;
GO

-- PROCEDIMIENTO N° 03 - RECURSOS ASISTENCIALES

CREATE OR ALTER PROCEDURE dbo.SP_RECURSOS_ASISTENCIALES

    @Anio SMALLINT,
    @Mes TINYINT,
    @Departamento NVARCHAR(255) = NULL

AS
BEGIN

    SET NOCOUNT ON;

    IF @Anio IS NULL OR @Anio NOT BETWEEN 2015 AND 2022
    BEGIN
        THROW 50032, 'Anio fuera del rango disponible.', 1;
    END;

    IF @Mes IS NULL OR @Mes NOT IN (6, 12)
    BEGIN
        THROW 50033, 'Seleccione junio o diciembre.', 1;
    END;

    SELECT
        T.Anio,
        T.Mes,
        U.Departamento,
        U.Ubigeo,
        R.NombreRed,
        E.NombreEstablecimiento,
        A.Servicio,
        A.Actividad,

        COUNT_BIG(*) AS RegistrosFuente,
        SUM(F.Cantidad) AS SumaRegistrada,
        MIN(F.Cantidad) AS ValorMinimo,
        MAX(F.Cantidad) AS ValorMaximo,

        CASE
            WHEN COUNT_BIG(*) > 1
            THEN 'REVISAR AGREGACION'
            ELSE 'REGISTRO UNICO'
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

    WHERE T.Anio = @Anio
      AND T.Mes = @Mes

      AND A.Actividad IN
      (
          N'Nro.Medicos',
          N'Nro.Cons.Fisico',
          N'Nro.Cons.Funcio',
          N'Horas Prog.',
          N'Hras.Efec.(Eje)'
      )

      AND (
          @Departamento IS NULL
          OR U.Departamento = @Departamento
      )

    GROUP BY
        T.Anio,
        T.Mes,
        U.Departamento,
        U.Ubigeo,
        R.NombreRed,
        E.NombreEstablecimiento,
        A.Servicio,
        A.Actividad

    ORDER BY
        U.Departamento,
        E.NombreEstablecimiento,
        A.Servicio,
        A.Actividad;

END;
GO