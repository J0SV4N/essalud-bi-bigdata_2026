USE DB_EsSalud_BI;
GO

SET XACT_ABORT ON;

BEGIN TRY

    BEGIN TRANSACTION;

    -- 1. Limpiar el area Staging oficial
    TRUNCATE TABLE dbo.STG_CONSULTA_EXTERNA;

    -- 2. Transferir los datos
    INSERT INTO dbo.STG_CONSULTA_EXTERNA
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
        FECHA_CORTE
    )
    SELECT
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
    FROM dbo.STG_IMPORTACION_CSV;

    -- 3. Validar cantidad de registros
    IF (
        SELECT COUNT_BIG(*)
        FROM dbo.STG_CONSULTA_EXTERNA
    ) <> 108043
    BEGIN
        THROW 50002,
        'Error en la transferencia de registros.', 1;
    END;

    COMMIT TRANSACTION;

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
GO

-- 4. Comparar ambas tablas
SELECT
    'STG_IMPORTACION_CSV' AS Tabla,
    COUNT_BIG(*) AS TotalRegistros
FROM dbo.STG_IMPORTACION_CSV

UNION ALL

SELECT
    'STG_CONSULTA_EXTERNA',
    COUNT_BIG(*)
FROM dbo.STG_CONSULTA_EXTERNA;
GO
