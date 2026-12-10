-- Ejecutar después de init.sql, antes de publicar las tablas de Trabajo Social.
IF COL_LENGTH('dbo.ts_tramite', 'avance') IS NULL
    ALTER TABLE dbo.ts_tramite ADD avance varchar(500) NULL;
GO

IF COL_LENGTH('dbo.ts_derivacion', 'respuesta') IS NULL
    ALTER TABLE dbo.ts_derivacion ADD respuesta varchar(500) NULL;
GO

IF COL_LENGTH('dbo.ts_derivacion', 'destino_integrado') IS NULL
    ALTER TABLE dbo.ts_derivacion ADD destino_integrado bit NULL;
GO

IF COL_LENGTH('dbo.ts_plan_egreso', 'acciones') IS NULL
    ALTER TABLE dbo.ts_plan_egreso ADD acciones varchar(1000) NULL;
GO

IF COL_LENGTH('dbo.ts_plan_egreso', 'alternativa_interna') IS NULL
    ALTER TABLE dbo.ts_plan_egreso ADD alternativa_interna varchar(500) NULL;
GO

IF COL_LENGTH('dbo.ts_plan_egreso', 'traslado') IS NULL
    ALTER TABLE dbo.ts_plan_egreso ADD traslado varchar(500) NULL;
GO

IF COL_LENGTH('dbo.ts_plan_egreso', 'fecha_egreso') IS NULL
    ALTER TABLE dbo.ts_plan_egreso ADD fecha_egreso datetime2 NULL;
GO

IF COL_LENGTH('dbo.ts_seguimiento', 'proximo_contacto') IS NULL
    ALTER TABLE dbo.ts_seguimiento ADD proximo_contacto datetime2 NULL;
GO

IF COL_LENGTH('dbo.ts_seguimiento', 'revision_citas') IS NULL
    ALTER TABLE dbo.ts_seguimiento ADD revision_citas varchar(500) NULL;
GO

IF COL_LENGTH('dbo.ts_queja', 'fecha_incidente') IS NULL
    ALTER TABLE dbo.ts_queja ADD fecha_incidente datetime2 NULL;
GO

IF COL_LENGTH('dbo.ts_queja', 'acciones') IS NULL
    ALTER TABLE dbo.ts_queja ADD acciones varchar(1000) NULL;
GO

IF COL_LENGTH('dbo.ts_queja', 'comunicacion') IS NULL
    ALTER TABLE dbo.ts_queja ADD comunicacion varchar(500) NULL;
GO

IF COL_LENGTH('dbo.ts_queja', 'escalada') IS NULL
    ALTER TABLE dbo.ts_queja ADD escalada bit NULL;
GO

IF COL_LENGTH('dbo.ts_intervencion_crisis', 'tipo_intervencion') IS NULL
    ALTER TABLE dbo.ts_intervencion_crisis ADD tipo_intervencion varchar(30) NULL;
GO

IF COL_LENGTH('dbo.ts_intervencion_crisis', 'medio') IS NULL
    ALTER TABLE dbo.ts_intervencion_crisis ADD medio varchar(40) NULL;
GO

IF COL_LENGTH('dbo.ts_intervencion_crisis', 'fecha_accion') IS NULL
    ALTER TABLE dbo.ts_intervencion_crisis ADD fecha_accion datetime2 NULL;
GO

IF COL_LENGTH('dbo.ts_intervencion_crisis', 'resultado_contacto') IS NULL
    ALTER TABLE dbo.ts_intervencion_crisis ADD resultado_contacto varchar(500) NULL;
GO

IF COL_LENGTH('dbo.ts_intervencion_crisis', 'familiar_responsable') IS NULL
    ALTER TABLE dbo.ts_intervencion_crisis ADD familiar_responsable varchar(200) NULL;
GO

IF COL_LENGTH('dbo.ts_intervencion_crisis', 'datos_contacto') IS NULL
    ALTER TABLE dbo.ts_intervencion_crisis ADD datos_contacto varchar(250) NULL;
GO

IF COL_LENGTH('dbo.ts_intervencion_crisis', 'identidad_confirmada_ref') IS NULL
    ALTER TABLE dbo.ts_intervencion_crisis ADD identidad_confirmada_ref varchar(200) NULL;
GO

IF COL_LENGTH('dbo.ts_intervencion_crisis', 'proximo_contacto') IS NULL
    ALTER TABLE dbo.ts_intervencion_crisis ADD proximo_contacto datetime2 NULL;
GO

IF COL_LENGTH('dbo.ts_aviso_autoridad', 'oficio_ref') IS NULL
    ALTER TABLE dbo.ts_aviso_autoridad ADD oficio_ref varchar(200) NULL;
GO

IF COL_LENGTH('dbo.ts_informe_social', 'complemento') IS NULL
    ALTER TABLE dbo.ts_informe_social ADD complemento nvarchar(max) NULL;
GO

IF OBJECT_ID('dbo.ts_resultado_donador') IS NULL
CREATE TABLE dbo.ts_resultado_donador (
    id_resultado int IDENTITY PRIMARY KEY,
    uuid uniqueidentifier NOT NULL UNIQUE,
    id_gestion_donadores int NOT NULL REFERENCES dbo.ts_gestion_donadores(id_gestion_donadores),
    referencia varchar(100) NOT NULL,
    resultado varchar(20) NOT NULL CHECK (resultado IN ('Apto','NoApto')),
    fecha datetime2 NOT NULL DEFAULT SYSUTCDATETIME(),
    UNIQUE (id_gestion_donadores, referencia)
);
GO

IF OBJECT_ID('dbo.ts_operacion') IS NULL
CREATE TABLE dbo.ts_operacion (
    operacion uniqueidentifier NOT NULL PRIMARY KEY,
    recurso uniqueidentifier NOT NULL,
    procedimiento sysname NOT NULL,
    actor uniqueidentifier NOT NULL,
    huella binary(32) NOT NULL,
    codigo varchar(3) NOT NULL,
    fecha datetime2 NOT NULL DEFAULT SYSUTCDATETIME()
);
GO

IF OBJECT_ID('dbo.ts_salida') IS NULL
CREATE TABLE dbo.ts_salida (
    id_salida int IDENTITY PRIMARY KEY,
    uuid uniqueidentifier NOT NULL DEFAULT NEWID() UNIQUE,
    tipo varchar(80) NOT NULL,
    datos nvarchar(max) NOT NULL,
    nota uniqueidentifier NULL,
    proximo_intento datetime2 NOT NULL DEFAULT SYSUTCDATETIME(),
    arrendamiento uniqueidentifier NULL,
    entregado bit NOT NULL DEFAULT 0
);
GO
