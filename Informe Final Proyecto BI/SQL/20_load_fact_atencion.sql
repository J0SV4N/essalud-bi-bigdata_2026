USE DB_EsSalud_BI;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @RegistrosOrigen BIGINT;
DECLARE @RegistrosCargados BIGINT;
DECLARE @Inicio DATETIME2 = SYSDATETIME();

BEGIN TRY

    BEGIN TRANSACTION;

    -- 1. Verificar que la tabla de hechos este vacia

    IF EXISTS (SELECT 1 FROM dbo.FACT_ATENCION)
    BEGIN
        THROW 50020,
        'La tabla FACT_ATENCION contiene registros.', 1;
    END;

    -- 2. Contabilizar registros del origen

    SELECT
        @RegistrosOrigen = COUNT_BIG(*)
    FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA;

    IF @RegistrosOrigen <> 108019
    BEGIN
        THROW 50021,
        'La cantidad de registros del origen no coincide.', 1;
    END;

    -- 3. Validar fecha de corte

    IF EXISTS
    (
        SELECT 1
        FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA
        WHERE TRY_CONVERT(DATE, FECHA_CORTE, 112) IS NULL
    )
    BEGIN
        THROW 50022,
        'Existen fechas de corte invalidas.', 1;
    END;

    -- 4. Cargar la tabla de hechos

    INSERT INTO dbo.FACT_ATENCION
    (
        IdTiempo,
        IdRed,
        IdEstablecimiento,
        IdUbicacion,
        IdActividad,
        Cantidad,
        NumeroRegistros,
        FechaCorte
    )

    SELECT
        T.IdTiempo,
        R.IdRed,
        E.IdEstablecimiento,
        U.IdUbicacion,
        A.IdActividad,
        CAST(S.CANTIDAD AS BIGINT),
        1,
        CONVERT(DATE, S.FECHA_CORTE, 112)

    FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA S

    INNER JOIN dbo.DIM_TIEMPO T
        ON S.PERIODO = T.Fecha

    INNER JOIN dbo.DIM_RED R
        ON S.SES_DESRED = R.NombreRed

    INNER JOIN dbo.DIM_ESTABLECIMIENTO E
        ON S.SES_DESCAS = E.NombreEstablecimiento
        AND S.SES_DESRED = E.NombreRed

    INNER JOIN dbo.DIM_UBICACION U
        ON S.DEPARTAMENTO = U.Departamento
        AND S.PROVINCIA = U.Provincia
        AND S.DISTRITO = U.Distrito
        AND S.UBIGEO = U.Ubigeo

    INNER JOIN dbo.DIM_ACTIVIDAD A
        ON S.DES_GRU = A.GrupoActividad
        AND S.DES_ACT = A.Actividad
        AND S.DES_SER = A.Servicio;

    -- 5. Contabilizar registros cargados

    SELECT
        @RegistrosCargados = COUNT_BIG(*)
    FROM dbo.FACT_ATENCION;

    -- 6. Validar que no existan perdidas de registros

    IF @RegistrosOrigen <> @RegistrosCargados
    BEGIN
        THROW 50023,
        'La carga no coincide con los registros del origen.', 1;
    END;

    COMMIT TRANSACTION;

    -- 7. Mostrar resultados de la carga

    SELECT
        'Carga de hechos exitosa' AS Resultado,
        @RegistrosOrigen AS RegistrosOrigen,
        @RegistrosCargados AS RegistrosCargados,
        @RegistrosOrigen - @RegistrosCargados
            AS Diferencia,

        DATEDIFF_BIG(
            MILLISECOND,
            @Inicio,
            SYSDATETIME()
        ) AS TiempoEjecucionMS;

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
GO