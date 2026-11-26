USE DB_EsSalud_BI;
GO

-- CREACION DE LA TABLA DE HECHOS

CREATE TABLE dbo.FACT_ATENCION
(
    IdAtencion BIGINT IDENTITY(1,1) PRIMARY KEY,

    IdTiempo INT NOT NULL,
    IdRed INT NOT NULL,
    IdEstablecimiento INT NOT NULL,
    IdUbicacion INT NOT NULL,
    IdActividad INT NOT NULL,

    Cantidad BIGINT NOT NULL,
    NumeroRegistros INT NOT NULL DEFAULT 1,
    FechaCorte DATE NULL,

    -- Restricciones de integridad

    CONSTRAINT CK_Fact_Cantidad
        CHECK (Cantidad > 0),

    CONSTRAINT CK_Fact_NumeroRegistros
        CHECK (NumeroRegistros = 1),

    -- Claves foraneas

    CONSTRAINT FK_Fact_Tiempo
        FOREIGN KEY (IdTiempo)
        REFERENCES dbo.DIM_TIEMPO(IdTiempo),

    CONSTRAINT FK_Fact_Red
        FOREIGN KEY (IdRed)
        REFERENCES dbo.DIM_RED(IdRed),

    CONSTRAINT FK_Fact_Establecimiento
        FOREIGN KEY (IdEstablecimiento)
        REFERENCES dbo.DIM_ESTABLECIMIENTO(IdEstablecimiento),

    CONSTRAINT FK_Fact_Ubicacion
        FOREIGN KEY (IdUbicacion)
        REFERENCES dbo.DIM_UBICACION(IdUbicacion),

    CONSTRAINT FK_Fact_Actividad
        FOREIGN KEY (IdActividad)
        REFERENCES dbo.DIM_ACTIVIDAD(IdActividad)
);
GO

-- Verificar estructura de la tabla

EXEC sp_help 'dbo.FACT_ATENCION';
GO