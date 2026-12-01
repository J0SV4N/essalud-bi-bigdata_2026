USE DB_EsSalud_BI;
GO

SET NOCOUNT ON;

IF OBJECT_ID('tempdb..#Base') IS NOT NULL DROP TABLE #Base;
IF OBJECT_ID('tempdb..#Escenario2x') IS NOT NULL DROP TABLE #Escenario2x;
IF OBJECT_ID('tempdb..#Escenario4x') IS NOT NULL DROP TABLE #Escenario4x;

SELECT *
INTO #Base
FROM dbo.FACT_ATENCION;

SELECT *
INTO #Escenario2x
FROM (
    SELECT * FROM #Base
    UNION ALL
    SELECT * FROM #Base
) AS Datos;

SELECT *
INTO #Escenario4x
FROM (
    SELECT * FROM #Base
    UNION ALL
    SELECT * FROM #Base
    UNION ALL
    SELECT * FROM #Base
    UNION ALL
    SELECT * FROM #Base
) AS Datos;

SELECT '1x' AS Escenario, COUNT_BIG(*) AS Registros
FROM #Base
UNION ALL
SELECT '2x', COUNT_BIG(*) FROM #Escenario2x
UNION ALL
SELECT '4x', COUNT_BIG(*) FROM #Escenario4x;

DECLARE @Resultados TABLE (
    Escenario VARCHAR(10),
    Repeticion INT,
    Registros BIGINT,
    Tiempo_ms DECIMAL(18,3)
);

DECLARE @Inicio DATETIME2(7);
DECLARE @Fin DATETIME2(7);
DECLARE @Filas BIGINT;
DECLARE @Rep INT;

SELECT @Filas = COUNT_BIG(*) FROM #Base;
SELECT @Filas = COUNT_BIG(*) FROM #Escenario2x;
SELECT @Filas = COUNT_BIG(*) FROM #Escenario4x;

SET @Rep = 1;

WHILE @Rep <= 3
BEGIN
    SET @Inicio = SYSDATETIME();

    SELECT @Filas = COUNT_BIG(*) FROM #Base;

    SET @Fin = SYSDATETIME();

    INSERT INTO @Resultados
    VALUES ('1x', @Rep, @Filas,
        DATEDIFF_BIG(MICROSECOND, @Inicio, @Fin) / 1000.0);

    SET @Rep = @Rep + 1;
END;

SET @Rep = 1;

WHILE @Rep <= 3
BEGIN
    SET @Inicio = SYSDATETIME();

    SELECT @Filas = COUNT_BIG(*) FROM #Escenario2x;

    SET @Fin = SYSDATETIME();

    INSERT INTO @Resultados
    VALUES ('2x', @Rep, @Filas,
        DATEDIFF_BIG(MICROSECOND, @Inicio, @Fin) / 1000.0);

    SET @Rep = @Rep + 1;
END;

SET @Rep = 1;

WHILE @Rep <= 3
BEGIN
    SET @Inicio = SYSDATETIME();

    SELECT @Filas = COUNT_BIG(*) FROM #Escenario4x;

    SET @Fin = SYSDATETIME();

    INSERT INTO @Resultados
    VALUES ('4x', @Rep, @Filas,
        DATEDIFF_BIG(MICROSECOND, @Inicio, @Fin) / 1000.0);

    SET @Rep = @Rep + 1;
END;

SELECT
    Escenario,
    Registros,
    COUNT(*) AS Repeticiones,
    CAST(AVG(Tiempo_ms) AS DECIMAL(18,3)) AS Tiempo_Promedio_ms,
    CAST(MIN(Tiempo_ms) AS DECIMAL(18,3)) AS Tiempo_Minimo_ms,
    CAST(MAX(Tiempo_ms) AS DECIMAL(18,3)) AS Tiempo_Maximo_ms
FROM @Resultados
GROUP BY Escenario, Registros
ORDER BY Registros;

SELECT *
FROM @Resultados
ORDER BY Registros, Repeticion;

SET NOCOUNT OFF;
