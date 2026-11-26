USE DB_EsSalud_BI;
GO

-- CONSULTA 01: Cantidad de registros por dimension

SELECT
    'DIM_TIEMPO' AS Tabla,
    COUNT_BIG(*) AS TotalRegistros
FROM dbo.DIM_TIEMPO

UNION ALL

SELECT 'DIM_RED', COUNT_BIG(*)
FROM dbo.DIM_RED

UNION ALL

SELECT 'DIM_ESTABLECIMIENTO', COUNT_BIG(*)
FROM dbo.DIM_ESTABLECIMIENTO

UNION ALL

SELECT 'DIM_UBICACION', COUNT_BIG(*)
FROM dbo.DIM_UBICACION

UNION ALL

SELECT 'DIM_ACTIVIDAD', COUNT_BIG(*)
FROM dbo.DIM_ACTIVIDAD;

-- CONSULTA 02: Periodos historicos

SELECT *
FROM dbo.DIM_TIEMPO
ORDER BY Fecha;

-- CONSULTA 03: Redes asistenciales

SELECT *
FROM dbo.DIM_RED
ORDER BY NombreRed;

-- CONSULTA 04: Muestra de establecimientos

SELECT TOP (20) *
FROM dbo.DIM_ESTABLECIMIENTO
ORDER BY NombreRed, NombreEstablecimiento;

-- CONSULTA 05: Ubicaciones geograficas

SELECT TOP (20) *
FROM dbo.DIM_UBICACION
ORDER BY Departamento, Provincia, Distrito;


-- CONSULTA 06: Verificar Azangaro

SELECT *
FROM dbo.DIM_UBICACION
WHERE Ubigeo = '210201';

-- CONSULTA 07: Actividades y servicios

SELECT *
FROM dbo.DIM_ACTIVIDAD
ORDER BY Actividad, Servicio;


-- CONSULTA 08: Actividades con alerta

SELECT *
FROM dbo.DIM_ACTIVIDAD
WHERE AlertaCodificacion = 1;