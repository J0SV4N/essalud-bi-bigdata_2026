USE DB_EsSalud_BI;
GO

SET XACT_ABORT ON;

BEGIN TRY

    BEGIN TRANSACTION;

    -- 1. Limpiar tabla destino para permitir replicacion
    TRUNCATE TABLE dbo.STG_CONSULTA_EXTERNA_LIMPIA;

    -- 2. Eliminar repeticiones segun las 12 columnas
    ;WITH DatosUnicos AS
    (
        SELECT DISTINCT
            PERIODO,
            SES_DESRED,
            SES_DESCAS,
            DES_GRU,
            DES_ACT,
            DES_SER,
            CANTIDAD,
            DEPARTAMENTO,
            PROVINCIA,
            DISTRITO,
            UBIGEO,
            FECHA_CORTE
        FROM dbo.STG_CONSULTA_EXTERNA
    )

    -- 3. Cargar los datos transformados
    INSERT INTO dbo.STG_CONSULTA_EXTERNA_LIMPIA
    (
        PERIODO,
        SES_DESRED,
        SES_DESCAS,
        DES_GRU,
        DES_ACT,
        DES_SER,
        CANTIDAD,
        DEPARTAMENTO,
        PROVINCIA,
        DISTRITO,
        UBIGEO,
        FECHA_CORTE,
        ALERTA_GEOGRAFICA,
        ALERTA_CODIFICACION
    )

    SELECT

        -- Convertir periodo YYYYMM a fecha mensual
        CONVERT(DATE, TRIM(PERIODO) + '01', 112),

        -- Normalizar espacios
        TRIM(SES_DESRED),
        TRIM(SES_DESCAS),
        TRIM(DES_GRU),
        TRIM(DES_ACT),

        -- Tratamiento de servicios sin descripcion
        COALESCE(
            NULLIF(TRIM(DES_SER), ''),
            N'SIN SERVICIO ESPECIFICADO'
        ),

        -- Conversion numerica
        CONVERT(INT, CONVERT(DECIMAL(19,4), CANTIDAD)),

        -- Normalizacion de departamentos
        CASE
            WHEN TRIM(DEPARTAMENTO) IN
                (N'JUNIN', N'JUNÍN')
                THEN N'JUNÍN'

            WHEN TRIM(DEPARTAMENTO) IN
                (N'SAN MARTIN', N'SAN MARTÍN')
                THEN N'SAN MARTÍN'

            ELSE TRIM(DEPARTAMENTO)
        END,

        TRIM(PROVINCIA),
        TRIM(DISTRITO),

        -- Conservar codigo geografico
        TRIM(UBIGEO),

        -- Convertir fecha de corte
        CONVERT(
            DATE,
            NULLIF(TRIM(FECHA_CORTE), ''),
            112
        ),

        -- Identificar inconsistencia geografica conocida
        CASE
            WHEN TRIM(DEPARTAMENTO) = N'AZANGARO'
                THEN 1
            ELSE 0
        END,

        -- Identificar actividad con caracteres incorrectos
        CASE
            WHEN TRIM(DES_ACT) LIKE N'%Prom.Dif%'
                THEN 1
            ELSE 0
        END

    FROM DatosUnicos;

    -- 4. Validar cantidad de registros esperados
    IF (
        SELECT COUNT_BIG(*)
        FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA
    ) <> 108019
    BEGIN
        THROW 50003,
        'La cantidad de registros limpios no coincide.', 1;
    END;

    COMMIT TRANSACTION;

    PRINT 'Proceso de limpieza completado.';

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
GO