USE DB_EsSalud_BI;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET LANGUAGE Spanish;

BEGIN TRY

    BEGIN TRANSACTION;

    -- Verificar que las dimensiones y hechos esten vacios

    IF EXISTS (SELECT 1 FROM dbo.FACT_ATENCION)
       OR EXISTS (SELECT 1 FROM dbo.DIM_TIEMPO)
       OR EXISTS (SELECT 1 FROM dbo.DIM_RED)
       OR EXISTS (SELECT 1 FROM dbo.DIM_ESTABLECIMIENTO)
       OR EXISTS (SELECT 1 FROM dbo.DIM_UBICACION)
       OR EXISTS (SELECT 1 FROM dbo.DIM_ACTIVIDAD)
    BEGIN
        THROW 50010,
        'Las tablas del Data Mart deben estar vacias.', 1;
    END;

    -- 1. CARGAR DIMENSION TIEMPO

    INSERT INTO dbo.DIM_TIEMPO
    (
        IdTiempo,
        Fecha,
        Anio,
        Mes,
        NombreMes,
        Trimestre,
        Semestre
    )
    SELECT DISTINCT
        YEAR(PERIODO) * 100 + MONTH(PERIODO),
        CAST(PERIODO AS DATE),
        YEAR(PERIODO),
        MONTH(PERIODO),
        DATENAME(MONTH, PERIODO),
        DATEPART(QUARTER, PERIODO),
        CASE
            WHEN MONTH(PERIODO) <= 6 THEN 1
            ELSE 2
        END
    FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA;


    -- 2. CARGAR DIMENSION RED

    INSERT INTO dbo.DIM_RED
    (
        NombreRed
    )
    SELECT DISTINCT
        SES_DESRED
    FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA;


    -- 3. CARGAR DIMENSION ESTABLECIMIENTO

    INSERT INTO dbo.DIM_ESTABLECIMIENTO
    (
        NombreEstablecimiento,
        NombreRed
    )
    SELECT DISTINCT
        SES_DESCAS,
        SES_DESRED
    FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA;


    -- 4. CARGAR DIMENSION UBICACION

    INSERT INTO dbo.DIM_UBICACION
    (
        Departamento,
        Provincia,
        Distrito,
        Ubigeo
    )
    SELECT DISTINCT
        DEPARTAMENTO,
        PROVINCIA,
        DISTRITO,
        UBIGEO
    FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA;


    -- 5. CARGAR DIMENSION ACTIVIDAD

    INSERT INTO dbo.DIM_ACTIVIDAD
    (
        GrupoActividad,
        Actividad,
        Servicio,
        AlertaCodificacion
    )
    SELECT
        DES_GRU,
        DES_ACT,
        DES_SER,
        MAX(CAST(ALERTA_CODIFICACION AS INT))
    FROM dbo.STG_CONSULTA_EXTERNA_LIMPIA
    GROUP BY
        DES_GRU,
        DES_ACT,
        DES_SER;


    -- 6. VALIDAR CANTIDADES ESPERADAS

    IF (SELECT COUNT(*) FROM dbo.DIM_TIEMPO) <> 16
       OR (SELECT COUNT(*) FROM dbo.DIM_RED) <> 33
       OR (SELECT COUNT(*) FROM dbo.DIM_ESTABLECIMIENTO) <> 413
       OR (SELECT COUNT(*) FROM dbo.DIM_UBICACION) <> 335
       OR (SELECT COUNT(*) FROM dbo.DIM_ACTIVIDAD) <> 43
    BEGIN
        THROW 50011,
        'Las cantidades dimensionales no coinciden.', 1;
    END;

    COMMIT TRANSACTION;

    SELECT
        'Carga de dimensiones exitosa' AS Resultado;

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
GO