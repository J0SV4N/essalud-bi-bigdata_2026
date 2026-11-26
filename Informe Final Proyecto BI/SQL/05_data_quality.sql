USE DB_EsSalud_BI;
GO

-- CONSULTA N° 01
SELECT
    COUNT_BIG(*) AS TotalRegistros,

    SUM(CASE
        WHEN DES_SER IS NULL
          OR LTRIM(RTRIM(DES_SER)) = ''
        THEN 1 ELSE 0
    END) AS ServiciosSinDescripcion,

    CAST(
        100.0 * SUM(CASE
            WHEN DES_SER IS NULL
              OR LTRIM(RTRIM(DES_SER)) = ''
            THEN 1 ELSE 0
        END) / NULLIF(COUNT_BIG(*), 0)
        AS DECIMAL(10,2)
    ) AS Porcentaje

FROM dbo.STG_CONSULTA_EXTERNA;

-- CONSULTA N° 02
SELECT
    DES_ACT AS Actividad,
    COUNT_BIG(*) AS TotalRegistros
FROM dbo.STG_CONSULTA_EXTERNA
GROUP BY DES_ACT
ORDER BY TotalRegistros DESC;

-- CONSULTA N° 03
SELECT
    DEPARTAMENTO,
    COUNT_BIG(*) AS TotalRegistros
FROM dbo.STG_CONSULTA_EXTERNA
GROUP BY DEPARTAMENTO
ORDER BY DEPARTAMENTO;

-- CONSULTA N° 04
SELECT
    DES_ACT AS Actividad,
    COUNT_BIG(*) AS TotalRegistros,

    SUM(CASE
        WHEN DES_SER IS NULL
          OR LTRIM(RTRIM(DES_SER)) = ''
        THEN 1 ELSE 0
    END) AS ServiciosSinDescripcion

FROM dbo.STG_CONSULTA_EXTERNA
GROUP BY DES_ACT
ORDER BY ServiciosSinDescripcion DESC;