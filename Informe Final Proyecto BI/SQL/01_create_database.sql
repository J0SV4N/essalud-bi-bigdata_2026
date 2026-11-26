-- 1. Crear la base de datos
CREATE DATABASE DB_EsSalud_BI;
GO

-- 2. Seleccionar la base de datos
USE DB_EsSalud_BI;
GO

-- 3. Verificar la creacion
SELECT
    name AS NombreBaseDatos,
    database_id AS Identificador,
    state_desc AS Estado
FROM sys.databases
WHERE name = 'DB_EsSalud_BI';
GO

-- 4. Verificar la base de datos activa
SELECT DB_NAME() AS BaseDatosActual;
GO

-- 5. Identificar la version de SQL Server
SELECT @@VERSION AS VersionSQLServer;
GO