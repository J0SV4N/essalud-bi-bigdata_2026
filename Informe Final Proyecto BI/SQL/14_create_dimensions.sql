USE DB_EsSalud_BI;
GO

-- CREACION DE LAS 5 DIMENSIONES

-- 1. DIMENSION TIEMPO

CREATE TABLE dbo.DIM_TIEMPO
(
    IdTiempo INT PRIMARY KEY,
    Fecha DATE NOT NULL UNIQUE,
    Anio SMALLINT NOT NULL,
    Mes TINYINT NOT NULL,
    NombreMes NVARCHAR(20) NOT NULL,
    Trimestre TINYINT NOT NULL,
    Semestre TINYINT NOT NULL,

    CONSTRAINT CK_Tiempo_Mes
        CHECK (Mes BETWEEN 1 AND 12),

    CONSTRAINT CK_Tiempo_Trimestre
        CHECK (Trimestre BETWEEN 1 AND 4),

    CONSTRAINT CK_Tiempo_Semestre
        CHECK (Semestre BETWEEN 1 AND 2)
);
GO

-- 2. DIMENSION RED ASISTENCIAL

CREATE TABLE dbo.DIM_RED
(
    IdRed INT IDENTITY(1,1) PRIMARY KEY,
    NombreRed NVARCHAR(255) NOT NULL UNIQUE
);
GO

-- 3. DIMENSION ESTABLECIMIENTO

CREATE TABLE dbo.DIM_ESTABLECIMIENTO
(
    IdEstablecimiento INT IDENTITY(1,1) PRIMARY KEY,
    NombreEstablecimiento NVARCHAR(255) NOT NULL,
    NombreRed NVARCHAR(255) NOT NULL,

    CONSTRAINT UQ_Establecimiento_Red
        UNIQUE (NombreRed, NombreEstablecimiento)
);
GO

-- 4. DIMENSION UBICACION

CREATE TABLE dbo.DIM_UBICACION
(
    IdUbicacion INT IDENTITY(1,1) PRIMARY KEY,
    Departamento NVARCHAR(255) NOT NULL,
    Provincia NVARCHAR(255) NOT NULL,
    Distrito NVARCHAR(255) NOT NULL,
    Ubigeo VARCHAR(6) NOT NULL,

    CONSTRAINT UQ_Ubicacion
        UNIQUE (Departamento, Provincia, Distrito, Ubigeo),

    CONSTRAINT CK_Ubicacion_Ubigeo
        CHECK (
            LEN(Ubigeo) = 6
            AND Ubigeo NOT LIKE '%[^0-9]%'
        )
);
GO

-- 5. DIMENSION ACTIVIDAD

CREATE TABLE dbo.DIM_ACTIVIDAD
(
    IdActividad INT IDENTITY(1,1) PRIMARY KEY,
    GrupoActividad NVARCHAR(255) NOT NULL,
    Actividad NVARCHAR(255) NOT NULL,
    Servicio NVARCHAR(255) NOT NULL,
    AlertaCodificacion BIT NOT NULL DEFAULT 0,

    CONSTRAINT UQ_Actividad_Servicio
        UNIQUE (GrupoActividad, Actividad, Servicio)
);
GO

-- 6. VERIFICAR CREACION DE DIMENSIONES

SELECT
    name AS NombreTabla,
    create_date AS FechaCreacion
FROM sys.tables
WHERE name LIKE 'DIM[_]%'
ORDER BY name;
GO