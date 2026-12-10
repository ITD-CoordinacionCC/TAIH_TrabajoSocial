-- ====================================================================
--  init.sql  —  Módulo Trabajo Social + Recursos Humanos (TAIH)
--  Sistema hospitalario modular — SQL Server
--  Mismas convenciones que Préstamos .NET:
--   - Idempotente (IF DB_ID / IF OBJECT_ID / IF NOT EXISTS / CREATE OR ALTER).
--   - Tablas en dbo, snake_case, con prefijo de módulo: paciente_ / ts_ / rh_.
--   - PK interna  id_<entidad> INT IDENTITY(1,1)  +  uuid UNIQUEIDENTIFIER
--     público (NEWID()) en las entidades de negocio; la API trabaja por uuid.
--   - Acceso solo por stored procedures (Dapper): get_ (lectura, va a la
--     RÉPLICA) y post_/patch_/delete_ (escritura, van a la PRIMARIA).
--     Los de escritura devuelven  SELECT 'codigo','mensaje'  (estilo HTTP).
--   - Usuario de aplicación con permisos mínimos.
--  Este script crea la PRIMARIA. La réplica recibe el esquema por la
--  publicación de replicación transaccional (ver setup de réplica aparte).
-- ====================================================================

-- 1) Base de datos
IF DB_ID('TAIH_TrabajoSocial') IS NULL
    CREATE DATABASE TAIH_TrabajoSocial;
GO
USE TAIH_TrabajoSocial;
GO
SET QUOTED_IDENTIFIER ON;
GO

-- ====================================================================
-- 2) RECURSOS HUMANOS  (primero: lo referencian paciente_ y ts_)
-- ====================================================================

IF OBJECT_ID('dbo.rh_rol') IS NULL
CREATE TABLE dbo.rh_rol (
    id_rol      INT IDENTITY(1,1) PRIMARY KEY,
    nombre      VARCHAR(80)  NOT NULL UNIQUE,
    descripcion VARCHAR(250) NULL
);
GO

IF OBJECT_ID('dbo.rh_area') IS NULL
CREATE TABLE dbo.rh_area (
    id_area          INT IDENTITY(1,1) PRIMARY KEY,
    uuid             UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    nombre           VARCHAR(120) NOT NULL,
    tipo             VARCHAR(60)  NULL,
    id_area_padre    INT NULL,
    id_jefe_empleado INT NULL,                 -- FK a rh_empleado (se agrega al final)
    activa           BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_area_padre FOREIGN KEY (id_area_padre) REFERENCES dbo.rh_area(id_area)
);
GO

IF OBJECT_ID('dbo.rh_puesto') IS NULL
CREATE TABLE dbo.rh_puesto (
    id_puesto   INT IDENTITY(1,1) PRIMARY KEY,
    uuid        UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    nombre      VARCHAR(120) NOT NULL,
    id_rol      INT NOT NULL,
    descripcion VARCHAR(250) NULL,
    activo      BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_puesto_rol FOREIGN KEY (id_rol) REFERENCES dbo.rh_rol(id_rol)
);
GO

IF OBJECT_ID('dbo.rh_empleado') IS NULL
CREATE TABLE dbo.rh_empleado (
    id_empleado   INT IDENTITY(1,1) PRIMARY KEY,
    uuid          UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    nombre        VARCHAR(200) NOT NULL,
    curp          VARCHAR(18)  NULL,
    contacto      VARCHAR(150) NULL,
    id_puesto     INT NOT NULL,
    id_area       INT NOT NULL,
    tipo_contrato VARCHAR(50)  NULL,
    fecha_ingreso DATE NOT NULL,
    fecha_baja    DATE NULL,
    estado        VARCHAR(10) NOT NULL DEFAULT 'Activo'
                  CONSTRAINT CK_empleado_estado CHECK (estado IN ('Activo','Inactivo')),
    CONSTRAINT FK_empleado_puesto FOREIGN KEY (id_puesto) REFERENCES dbo.rh_puesto(id_puesto),
    CONSTRAINT FK_empleado_area   FOREIGN KEY (id_area)   REFERENCES dbo.rh_area(id_area)
);
GO

-- FK circular rh_area.id_jefe_empleado -> rh_empleado (una vez que ambas existen)
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_area_jefe')
    ALTER TABLE dbo.rh_area
        ADD CONSTRAINT FK_area_jefe FOREIGN KEY (id_jefe_empleado) REFERENCES dbo.rh_empleado(id_empleado);
GO

IF OBJECT_ID('dbo.rh_plaza') IS NULL
CREATE TABLE dbo.rh_plaza (
    id_plaza  INT IDENTITY(1,1) PRIMARY KEY,
    id_puesto INT NOT NULL,
    id_area   INT NOT NULL,
    ocupada   BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_plaza_puesto FOREIGN KEY (id_puesto) REFERENCES dbo.rh_puesto(id_puesto),
    CONSTRAINT FK_plaza_area   FOREIGN KEY (id_area)   REFERENCES dbo.rh_area(id_area)
);
GO

IF OBJECT_ID('dbo.rh_rol_por_modulo') IS NULL
CREATE TABLE dbo.rh_rol_por_modulo (
    id_rol_por_modulo INT IDENTITY(1,1) PRIMARY KEY,
    id_area           INT NOT NULL,
    id_rol            INT NOT NULL,
    CONSTRAINT FK_rolmod_area FOREIGN KEY (id_area) REFERENCES dbo.rh_area(id_area),
    CONSTRAINT FK_rolmod_rol  FOREIGN KEY (id_rol)  REFERENCES dbo.rh_rol(id_rol),
    CONSTRAINT UQ_rol_por_modulo UNIQUE (id_area, id_rol)
);
GO

IF OBJECT_ID('dbo.rh_turno') IS NULL
CREATE TABLE dbo.rh_turno (
    id_turno    INT IDENTITY(1,1) PRIMARY KEY,
    nombre      VARCHAR(40) NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fin    TIME NOT NULL
);
GO

IF OBJECT_ID('dbo.rh_asignacion_turno') IS NULL
CREATE TABLE dbo.rh_asignacion_turno (
    id_asignacion_turno INT IDENTITY(1,1) PRIMARY KEY,
    uuid        UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_empleado INT NOT NULL,
    id_turno    INT NOT NULL,
    id_area     INT NOT NULL,
    fecha       DATE NOT NULL,
    es_guardia  BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_asigturno_empleado FOREIGN KEY (id_empleado) REFERENCES dbo.rh_empleado(id_empleado),
    CONSTRAINT FK_asigturno_turno    FOREIGN KEY (id_turno)    REFERENCES dbo.rh_turno(id_turno),
    CONSTRAINT FK_asigturno_area     FOREIGN KEY (id_area)     REFERENCES dbo.rh_area(id_area)
);
GO

IF OBJECT_ID('dbo.rh_asistencia') IS NULL
CREATE TABLE dbo.rh_asistencia (
    id_asistencia INT IDENTITY(1,1) PRIMARY KEY,
    id_empleado   INT NOT NULL,
    fecha         DATE NOT NULL,
    hora_entrada  TIME NULL,
    hora_salida   TIME NULL,
    estado        VARCHAR(10) NOT NULL DEFAULT 'Normal'
                  CONSTRAINT CK_asistencia_estado CHECK (estado IN ('Normal','Retardo','Falta')),
    CONSTRAINT FK_asistencia_empleado FOREIGN KEY (id_empleado) REFERENCES dbo.rh_empleado(id_empleado)
);
GO

IF OBJECT_ID('dbo.rh_incidencia') IS NULL
CREATE TABLE dbo.rh_incidencia (
    id_incidencia INT IDENTITY(1,1) PRIMARY KEY,
    uuid          UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_empleado   INT NOT NULL,
    tipo          VARCHAR(20) NOT NULL
                  CONSTRAINT CK_incidencia_tipo CHECK (tipo IN ('Falta','Permiso','Vacaciones','Incapacidad')),
    fecha_inicio  DATE NOT NULL,
    fecha_fin     DATE NOT NULL,
    motivo        VARCHAR(250) NULL,
    documento     VARCHAR(250) NULL,
    estado        VARCHAR(15) NOT NULL DEFAULT 'PorAutorizar'
                  CONSTRAINT CK_incidencia_estado CHECK (estado IN ('PorAutorizar','Autorizada','Rechazada')),
    CONSTRAINT FK_incidencia_empleado FOREIGN KEY (id_empleado) REFERENCES dbo.rh_empleado(id_empleado)
);
GO

IF OBJECT_ID('dbo.rh_movimiento_personal') IS NULL
CREATE TABLE dbo.rh_movimiento_personal (
    id_movimiento      INT IDENTITY(1,1) PRIMARY KEY,
    id_empleado        INT NOT NULL,
    id_puesto_anterior INT NULL,
    id_puesto_nuevo    INT NULL,
    id_area_anterior   INT NULL,
    id_area_nueva      INT NULL,
    fecha_vigencia     DATE NOT NULL,
    motivo             VARCHAR(250) NULL,
    CONSTRAINT FK_mov_empleado   FOREIGN KEY (id_empleado)        REFERENCES dbo.rh_empleado(id_empleado),
    CONSTRAINT FK_mov_puesto_ant FOREIGN KEY (id_puesto_anterior) REFERENCES dbo.rh_puesto(id_puesto),
    CONSTRAINT FK_mov_puesto_nue FOREIGN KEY (id_puesto_nuevo)    REFERENCES dbo.rh_puesto(id_puesto),
    CONSTRAINT FK_mov_area_ant   FOREIGN KEY (id_area_anterior)   REFERENCES dbo.rh_area(id_area),
    CONSTRAINT FK_mov_area_nue   FOREIGN KEY (id_area_nueva)      REFERENCES dbo.rh_area(id_area)
);
GO

-- ====================================================================
-- 3) PACIENTE  (lo que Trabajo Social guarda del paciente)
--    La identidad es de Expediente Clínico: id_paciente NO es IDENTITY,
--    es el identificador que viene de Expediente. Aquí solo un espejo.
-- ====================================================================

IF OBJECT_ID('dbo.paciente_paciente') IS NULL
CREATE TABLE dbo.paciente_paciente (
    id_paciente          INT PRIMARY KEY,         -- viene de Expediente (no IDENTITY)
    nombre               VARCHAR(200) NULL,       -- espejo (solo lectura)
    curp                 VARCHAR(18)  NULL,       -- espejo
    fecha_nacimiento     DATE NULL,               -- espejo
    sexo                 CHAR(1) NULL,
    fecha_sincronizacion DATETIME2 NULL
);
GO

IF OBJECT_ID('dbo.paciente_familiar') IS NULL
CREATE TABLE dbo.paciente_familiar (
    id_familiar    INT IDENTITY(1,1) PRIMARY KEY,
    uuid           UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_paciente    INT NOT NULL,
    nombre         VARCHAR(200) NOT NULL,
    parentesco     VARCHAR(50)  NULL,
    contacto       VARCHAR(150) NULL,
    es_responsable BIT NOT NULL DEFAULT 0,
    fecha_registro DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_familiar_paciente FOREIGN KEY (id_paciente) REFERENCES dbo.paciente_paciente(id_paciente)
);
GO

IF OBJECT_ID('dbo.paciente_derechohabiencia') IS NULL
CREATE TABLE dbo.paciente_derechohabiencia (
    id_derechohabiencia INT IDENTITY(1,1) PRIMARY KEY,
    uuid                UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_paciente         INT NOT NULL,
    institucion         VARCHAR(40) NOT NULL,     -- IMSS, ISSSTE, PEMEX, SEDENA, Otra, Ninguna
    numero_afiliacion   VARCHAR(50) NULL,
    estado              VARCHAR(25) NOT NULL DEFAULT 'PorVerificar'
                        CONSTRAINT CK_derechohab_estado CHECK
                        (estado IN ('Vigente','NoVigente','SinDerechohabiencia','PorVerificar')),
    fecha_registro      DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    id_empleado         INT NULL,
    CONSTRAINT FK_derechohab_paciente FOREIGN KEY (id_paciente) REFERENCES dbo.paciente_paciente(id_paciente),
    CONSTRAINT FK_derechohab_empleado FOREIGN KEY (id_empleado) REFERENCES dbo.rh_empleado(id_empleado)
);
GO

-- ====================================================================
-- 4) TRABAJO SOCIAL
-- ====================================================================

-- Catálogos
IF OBJECT_ID('dbo.ts_prioridad') IS NULL
CREATE TABLE dbo.ts_prioridad (
    id_prioridad INT IDENTITY(1,1) PRIMARY KEY,
    nombre       VARCHAR(20) NOT NULL UNIQUE,     -- Urgente, Alta, Normal
    descripcion  VARCHAR(200) NULL
);
GO

IF OBJECT_ID('dbo.ts_nivel_socioeconomico') IS NULL
CREATE TABLE dbo.ts_nivel_socioeconomico (
    id_nivel    INT IDENTITY(1,1) PRIMARY KEY,
    nombre      VARCHAR(40) NOT NULL UNIQUE,
    descripcion VARCHAR(200) NULL                 -- sin cuota: solo clasificación
);
GO

IF OBJECT_ID('dbo.ts_solicitud') IS NULL
CREATE TABLE dbo.ts_solicitud (
    id_solicitud         INT IDENTITY(1,1) PRIMARY KEY,
    uuid                 UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_paciente          INT NOT NULL,
    modulo_origen        VARCHAR(50) NOT NULL,
    servicio             VARCHAR(100) NULL,
    motivo               VARCHAR(500) NULL,
    id_prioridad         INT NOT NULL,
    solicitante          VARCHAR(200) NULL,
    ubicacion            VARCHAR(100) NULL,
    estado               VARCHAR(15) NOT NULL DEFAULT 'Recibida'
                         CONSTRAINT CK_solicitud_estado CHECK
                         (estado IN ('Recibida','Asignada','EnAtencion','Atendida','Rechazada','Redirigida')),
    id_empleado_asignado INT NULL,
    respuesta            VARCHAR(1000) NULL,
    fecha_recepcion      DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    fecha_respuesta      DATETIME2 NULL,
    CONSTRAINT FK_solicitud_paciente  FOREIGN KEY (id_paciente)          REFERENCES dbo.paciente_paciente(id_paciente),
    CONSTRAINT FK_solicitud_prioridad FOREIGN KEY (id_prioridad)         REFERENCES dbo.ts_prioridad(id_prioridad),
    CONSTRAINT FK_solicitud_empleado  FOREIGN KEY (id_empleado_asignado) REFERENCES dbo.rh_empleado(id_empleado)
);
GO

IF OBJECT_ID('dbo.ts_caso_social') IS NULL
CREATE TABLE dbo.ts_caso_social (
    id_caso                INT IDENTITY(1,1) PRIMARY KEY,
    uuid                   UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_paciente            INT NOT NULL,
    episodio               VARCHAR(30) NULL,
    origen                 VARCHAR(50) NULL,
    id_empleado_responsable INT NULL,
    estado                 VARCHAR(10) NOT NULL DEFAULT 'Abierto'
                           CONSTRAINT CK_caso_estado CHECK (estado IN ('Abierto','Cerrado')),
    motivo_cierre          VARCHAR(100) NULL,
    es_medico_legal        BIT NOT NULL DEFAULT 0,
    fecha_apertura         DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    fecha_cierre           DATETIME2 NULL,
    CONSTRAINT FK_caso_paciente FOREIGN KEY (id_paciente)             REFERENCES dbo.paciente_paciente(id_paciente),
    CONSTRAINT FK_caso_empleado FOREIGN KEY (id_empleado_responsable) REFERENCES dbo.rh_empleado(id_empleado)
);
GO
-- RN-01: solo un caso 'Abierto' por paciente + episodio
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'UX_caso_abierto')
    CREATE UNIQUE INDEX UX_caso_abierto ON dbo.ts_caso_social(id_paciente, episodio) WHERE estado = 'Abierto';
GO

IF OBJECT_ID('dbo.ts_valoracion') IS NULL
CREATE TABLE dbo.ts_valoracion (
    id_valoracion          INT IDENTITY(1,1) PRIMARY KEY,
    uuid                   UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_caso                INT NOT NULL,
    tipo                   VARCHAR(10) NOT NULL
                           CONSTRAINT CK_valoracion_tipo CHECK (tipo IN ('Inicial','Urgencia')),
    condiciones_familiares VARCHAR(1000) NULL,
    condiciones_sociales   VARCHAR(1000) NULL,
    condiciones_culturales VARCHAR(500)  NULL,
    fecha                  DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    id_empleado            INT NULL,
    CONSTRAINT FK_valoracion_caso     FOREIGN KEY (id_caso)     REFERENCES dbo.ts_caso_social(id_caso),
    CONSTRAINT FK_valoracion_empleado FOREIGN KEY (id_empleado) REFERENCES dbo.rh_empleado(id_empleado)
);
GO

IF OBJECT_ID('dbo.ts_factor_riesgo') IS NULL
CREATE TABLE dbo.ts_factor_riesgo (
    id_factor_riesgo INT IDENTITY(1,1) PRIMARY KEY,
    id_valoracion    INT NOT NULL,
    tipo             VARCHAR(60) NOT NULL,
    CONSTRAINT FK_factor_valoracion FOREIGN KEY (id_valoracion) REFERENCES dbo.ts_valoracion(id_valoracion)
);
GO

IF OBJECT_ID('dbo.ts_estudio_socioeconomico') IS NULL
CREATE TABLE dbo.ts_estudio_socioeconomico (
    id_estudio       INT IDENTITY(1,1) PRIMARY KEY,
    uuid             UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_caso          INT NOT NULL,
    id_nivel         INT NULL,
    ingreso_familiar DECIMAL(10,2) NULL,
    dependientes     INT NULL,
    vivienda         VARCHAR(200) NULL,
    ocupacion        VARCHAR(100) NULL,
    puntaje          INT NULL,
    es_provisional   BIT NOT NULL DEFAULT 0,
    fecha_vencimiento DATE NULL,                  -- solo provisional (RN-06)
    estado           VARCHAR(12) NOT NULL DEFAULT 'Vigente'
                     CONSTRAINT CK_estudio_estado CHECK (estado IN ('Provisional','Vigente','Historico')),
    fecha            DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    id_empleado      INT NULL,
    CONSTRAINT FK_estudio_caso     FOREIGN KEY (id_caso)     REFERENCES dbo.ts_caso_social(id_caso),
    CONSTRAINT FK_estudio_nivel    FOREIGN KEY (id_nivel)    REFERENCES dbo.ts_nivel_socioeconomico(id_nivel),
    CONSTRAINT FK_estudio_empleado FOREIGN KEY (id_empleado) REFERENCES dbo.rh_empleado(id_empleado)
);
GO

IF OBJECT_ID('dbo.ts_orientacion') IS NULL
CREATE TABLE dbo.ts_orientacion (
    id_orientacion     INT IDENTITY(1,1) PRIMARY KEY,
    uuid               UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_caso            INT NOT NULL,
    dirigido_a         VARCHAR(50)  NULL,
    tema               VARCHAR(120) NULL,
    contenido          VARCHAR(1000) NULL,
    material_entregado VARCHAR(200) NULL,
    fecha              DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    id_empleado        INT NULL,
    CONSTRAINT FK_orientacion_caso     FOREIGN KEY (id_caso)     REFERENCES dbo.ts_caso_social(id_caso),
    CONSTRAINT FK_orientacion_empleado FOREIGN KEY (id_empleado) REFERENCES dbo.rh_empleado(id_empleado)
);
GO

IF OBJECT_ID('dbo.ts_tramite') IS NULL
CREATE TABLE dbo.ts_tramite (
    id_tramite       INT IDENTITY(1,1) PRIMARY KEY,
    uuid             UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_caso          INT NOT NULL,
    tipo             VARCHAR(120) NULL,
    area_responsable VARCHAR(120) NULL,
    fecha_compromiso DATE NULL,
    estado           VARCHAR(12) NOT NULL DEFAULT 'EnGestion'
                     CONSTRAINT CK_tramite_estado CHECK (estado IN ('EnGestion','Concluido','Rechazado')),
    fecha            DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_tramite_caso FOREIGN KEY (id_caso) REFERENCES dbo.ts_caso_social(id_caso)
);
GO

IF OBJECT_ID('dbo.ts_derivacion') IS NULL
CREATE TABLE dbo.ts_derivacion (
    id_derivacion  INT IDENTITY(1,1) PRIMARY KEY,
    uuid           UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_caso        INT NOT NULL,
    modulo_destino VARCHAR(80) NOT NULL,
    motivo         VARCHAR(500) NULL,
    id_prioridad   INT NULL,
    estado         VARCHAR(12) NOT NULL DEFAULT 'EnGestion'
                   CONSTRAINT CK_derivacion_estado CHECK (estado IN ('EnGestion','Confirmada','Rechazada')),
    fecha          DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_derivacion_caso      FOREIGN KEY (id_caso)      REFERENCES dbo.ts_caso_social(id_caso),
    CONSTRAINT FK_derivacion_prioridad FOREIGN KEY (id_prioridad) REFERENCES dbo.ts_prioridad(id_prioridad)
);
GO

IF OBJECT_ID('dbo.ts_plan_egreso') IS NULL
CREATE TABLE dbo.ts_plan_egreso (
    id_plan_egreso      INT IDENTITY(1,1) PRIMARY KEY,
    uuid                UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_caso             INT NOT NULL,
    fecha_probable_alta DATE NULL,
    necesidades         VARCHAR(1000) NULL,
    estado              VARCHAR(16) NOT NULL DEFAULT 'SinPlan'
                        CONSTRAINT CK_plan_estado CHECK
                        (estado IN ('SinPlan','PlanRegistrado','ApoyoConfirmado','ConPendientes')),
    pendientes          VARCHAR(500) NULL,
    fecha               DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_plan_caso FOREIGN KEY (id_caso) REFERENCES dbo.ts_caso_social(id_caso)
);
GO

IF OBJECT_ID('dbo.ts_seguimiento') IS NULL
CREATE TABLE dbo.ts_seguimiento (
    id_seguimiento INT IDENTITY(1,1) PRIMARY KEY,
    uuid           UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_caso        INT NOT NULL,
    tipo           VARCHAR(12) NOT NULL
                   CONSTRAINT CK_seguimiento_tipo CHECK (tipo IN ('Estancia','PostEgreso')),
    medio          VARCHAR(40) NULL,
    resultado      VARCHAR(500) NULL,
    pendientes     VARCHAR(500) NULL,
    fecha          DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_seguimiento_caso FOREIGN KEY (id_caso) REFERENCES dbo.ts_caso_social(id_caso)
);
GO

IF OBJECT_ID('dbo.ts_queja') IS NULL
CREATE TABLE dbo.ts_queja (
    id_queja         INT IDENTITY(1,1) PRIMARY KEY,
    uuid             UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_paciente      INT NULL,
    id_caso          INT NULL,
    tipo_incidente   VARCHAR(80) NULL,
    area_involucrada VARCHAR(120) NULL,
    involucrados     VARCHAR(250) NULL,
    estado           VARCHAR(12) NOT NULL DEFAULT 'Abierta'
                     CONSTRAINT CK_queja_estado CHECK (estado IN ('Abierta','EnAtencion','Resuelta')),
    resolucion       VARCHAR(1000) NULL,
    anonima          BIT NOT NULL DEFAULT 0,
    fecha_apertura   DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    fecha_cierre     DATETIME2 NULL,
    CONSTRAINT FK_queja_paciente FOREIGN KEY (id_paciente) REFERENCES dbo.paciente_paciente(id_paciente),
    CONSTRAINT FK_queja_caso     FOREIGN KEY (id_caso)     REFERENCES dbo.ts_caso_social(id_caso)
);
GO

IF OBJECT_ID('dbo.ts_intervencion_crisis') IS NULL
CREATE TABLE dbo.ts_intervencion_crisis (
    id_intervencion INT IDENTITY(1,1) PRIMARY KEY,
    uuid            UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_caso         INT NOT NULL,
    situacion       VARCHAR(1000) NULL,
    involucrados    VARCHAR(250) NULL,
    acompanamiento  VARCHAR(500) NULL,
    acuerdos        VARCHAR(500) NULL,
    fecha           DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_intervencion_caso FOREIGN KEY (id_caso) REFERENCES dbo.ts_caso_social(id_caso)
);
GO

IF OBJECT_ID('dbo.ts_aviso_autoridad') IS NULL
CREATE TABLE dbo.ts_aviso_autoridad (
    id_aviso      INT IDENTITY(1,1) PRIMARY KEY,
    uuid          UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_caso       INT NOT NULL,
    tipo_caso     VARCHAR(80) NULL,
    autoridad     VARCHAR(120) NULL,
    fecha_hora    DATETIME2 NULL,
    medio         VARCHAR(60) NULL,
    numero_oficio VARCHAR(60) NULL,
    quien_recibe  VARCHAR(200) NULL,
    respuesta     VARCHAR(500) NULL,
    fecha         DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_aviso_caso FOREIGN KEY (id_caso) REFERENCES dbo.ts_caso_social(id_caso)
);
GO

IF OBJECT_ID('dbo.ts_informe_social') IS NULL
CREATE TABLE dbo.ts_informe_social (
    id_informe       INT IDENTITY(1,1) PRIMARY KEY,
    uuid             UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_caso          INT NOT NULL,
    contenido        NVARCHAR(MAX) NULL,
    firmado          BIT NOT NULL DEFAULT 0,
    id_empleado      INT NULL,
    fecha_generacion DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_informe_caso     FOREIGN KEY (id_caso)     REFERENCES dbo.ts_caso_social(id_caso),
    CONSTRAINT FK_informe_empleado FOREIGN KEY (id_empleado) REFERENCES dbo.rh_empleado(id_empleado)
);
GO

IF OBJECT_ID('dbo.ts_gestion_donadores') IS NULL
CREATE TABLE dbo.ts_gestion_donadores (
    id_gestion_donadores INT IDENTITY(1,1) PRIMARY KEY,
    uuid                 UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_caso              INT NOT NULL,
    cirugia_ref          VARCHAR(60) NULL,        -- referencia a la cirugía (Quirófano)
    donadores_requeridos INT NULL,
    fecha_limite         DATE NULL,
    estado               VARCHAR(30) NULL,        -- la elegibilidad vive en Banco de Sangre
    fecha                DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_donadores_caso FOREIGN KEY (id_caso) REFERENCES dbo.ts_caso_social(id_caso)
);
GO

IF OBJECT_ID('dbo.ts_validacion_prequirurgica') IS NULL
CREATE TABLE dbo.ts_validacion_prequirurgica (
    id_validacion INT IDENTITY(1,1) PRIMARY KEY,
    uuid          UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_paciente   INT NOT NULL,
    cirugia_ref   VARCHAR(60) NULL,
    dictamen      VARCHAR(18) NOT NULL
                  CONSTRAINT CK_validacion_dictamen CHECK (dictamen IN ('Apto','NoApto','AptoConPendientes')),
    motivos       VARCHAR(500) NULL,
    fecha         DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    id_empleado   INT NULL,
    CONSTRAINT FK_validacion_paciente FOREIGN KEY (id_paciente) REFERENCES dbo.paciente_paciente(id_paciente),
    CONSTRAINT FK_validacion_empleado FOREIGN KEY (id_empleado) REFERENCES dbo.rh_empleado(id_empleado)
);
GO

IF OBJECT_ID('dbo.ts_formato_egreso_rn') IS NULL
CREATE TABLE dbo.ts_formato_egreso_rn (
    id_formato        INT IDENTITY(1,1) PRIMARY KEY,
    uuid              UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_paciente_madre INT NOT NULL,
    id_paciente_bebe  INT NULL,
    solicitado_por    VARCHAR(50) NULL,           -- normalmente Piso
    quien_recibe      VARCHAR(200) NULL,
    estado            VARCHAR(30) NULL,
    firmado           BIT NOT NULL DEFAULT 0,
    autorizado        BIT NOT NULL DEFAULT 0,
    id_empleado       INT NULL,                   -- trabajador social que lo genera
    id_coordinador    INT NULL,                   -- coordinador que autoriza
    fecha_generacion  DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_formato_madre       FOREIGN KEY (id_paciente_madre) REFERENCES dbo.paciente_paciente(id_paciente),
    CONSTRAINT FK_formato_bebe        FOREIGN KEY (id_paciente_bebe)  REFERENCES dbo.paciente_paciente(id_paciente),
    CONSTRAINT FK_formato_empleado    FOREIGN KEY (id_empleado)       REFERENCES dbo.rh_empleado(id_empleado),
    CONSTRAINT FK_formato_coordinador FOREIGN KEY (id_coordinador)    REFERENCES dbo.rh_empleado(id_empleado)
);
GO

IF OBJECT_ID('dbo.ts_nota_social') IS NULL
CREATE TABLE dbo.ts_nota_social (
    id_nota               INT IDENTITY(1,1) PRIMARY KEY,
    uuid                  UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_paciente           INT NOT NULL,
    id_caso               INT NULL,
    tipo                  VARCHAR(50) NULL,
    contenido             NVARCHAR(MAX) NULL,
    autor                 VARCHAR(200) NULL,
    estado_sincronizacion VARCHAR(12) NOT NULL DEFAULT 'Pendiente'
                          CONSTRAINT CK_nota_sync CHECK (estado_sincronizacion IN ('Pendiente','Sincronizada')),
    fecha_envio           DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_nota_paciente FOREIGN KEY (id_paciente) REFERENCES dbo.paciente_paciente(id_paciente),
    CONSTRAINT FK_nota_caso     FOREIGN KEY (id_caso)     REFERENCES dbo.ts_caso_social(id_caso)
);
GO

IF OBJECT_ID('dbo.ts_evento_recibido') IS NULL
CREATE TABLE dbo.ts_evento_recibido (
    id_evento     INT IDENTITY(1,1) PRIMARY KEY,
    uuid          UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID() UNIQUE,
    id_paciente   INT NOT NULL,
    tipo          VARCHAR(40) NOT NULL,           -- altaProgramada, defuncion, altaVoluntaria, abandono, inasistencia
    modulo_origen VARCHAR(50) NULL,
    fecha         DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    procesado     BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_evento_paciente FOREIGN KEY (id_paciente) REFERENCES dbo.paciente_paciente(id_paciente)
);
GO

-- ====================================================================
-- 5) Datos semilla (catálogos)
-- ====================================================================
IF NOT EXISTS (SELECT 1 FROM dbo.rh_rol)
    INSERT INTO dbo.rh_rol (nombre, descripcion) VALUES
        ('Recepcionista', NULL), ('Enfermería', NULL), ('Médico', NULL),
        ('Administrador', 'Administra su módulo'),
        ('Trabajador Social', NULL), ('Coordinador de Trabajo Social', NULL),
        ('Administrador de RH', NULL);
GO
IF NOT EXISTS (SELECT 1 FROM dbo.rh_area)
    INSERT INTO dbo.rh_area (nombre, tipo) VALUES
        ('Urgencias','servicio'), ('Piso Hospitalario','servicio'), ('Quirófano','servicio'),
        ('Consulta Externa','servicio'), ('Trabajo Social','servicio'), ('Recursos Humanos','administrativa');
GO
IF NOT EXISTS (SELECT 1 FROM dbo.rh_puesto)
    INSERT INTO dbo.rh_puesto (nombre, id_rol) VALUES
        ('Trabajador Social',            (SELECT id_rol FROM dbo.rh_rol WHERE nombre='Trabajador Social')),
        ('Coordinador de Trabajo Social',(SELECT id_rol FROM dbo.rh_rol WHERE nombre='Coordinador de Trabajo Social'));
GO
IF NOT EXISTS (SELECT 1 FROM dbo.rh_empleado)
    INSERT INTO dbo.rh_empleado (nombre, curp, id_puesto, id_area, tipo_contrato, fecha_ingreso) VALUES
        ('Trabajador Social Demo', NULL,
            (SELECT id_puesto FROM dbo.rh_puesto WHERE nombre='Trabajador Social'),
            (SELECT id_area   FROM dbo.rh_area   WHERE nombre='Trabajo Social'), 'Base', '2026-01-15'),
        ('Coordinador Demo', NULL,
            (SELECT id_puesto FROM dbo.rh_puesto WHERE nombre='Coordinador de Trabajo Social'),
            (SELECT id_area   FROM dbo.rh_area   WHERE nombre='Trabajo Social'), 'Base', '2025-08-01');
GO
-- Roles por módulo (ejemplo del documento: Urgencias)
IF NOT EXISTS (SELECT 1 FROM dbo.rh_rol_por_modulo)
    INSERT INTO dbo.rh_rol_por_modulo (id_area, id_rol)
    SELECT (SELECT id_area FROM dbo.rh_area WHERE nombre='Urgencias'), id_rol
    FROM dbo.rh_rol WHERE nombre IN ('Recepcionista','Enfermería','Médico','Administrador');
GO
IF NOT EXISTS (SELECT 1 FROM dbo.rh_turno)
    INSERT INTO dbo.rh_turno (nombre, hora_inicio, hora_fin) VALUES
        ('Matutino','07:00','15:00'), ('Vespertino','15:00','23:00'), ('Nocturno','23:00','07:00');
GO
IF NOT EXISTS (SELECT 1 FROM dbo.ts_prioridad)
    INSERT INTO dbo.ts_prioridad (nombre, descripcion) VALUES
        ('Urgente','Atención inmediata'), ('Alta','Atención el mismo día'), ('Normal','Atención en turno');
GO
IF NOT EXISTS (SELECT 1 FROM dbo.ts_nivel_socioeconomico)
    INSERT INTO dbo.ts_nivel_socioeconomico (nombre, descripcion) VALUES
        ('Nivel 1','Clasificación social 1'), ('Nivel 2','Clasificación social 2'),
        ('Nivel 3','Clasificación social 3'), ('Nivel 4','Clasificación social 4'),
        ('Nivel 5','Clasificación social 5');
GO
-- Paciente de ejemplo (id proveniente de Expediente)
IF NOT EXISTS (SELECT 1 FROM dbo.paciente_paciente)
    INSERT INTO dbo.paciente_paciente (id_paciente, nombre, curp, sexo) VALUES
        (1001, 'Paciente Demo', 'XXXX000000XXXXXX01', 'M');
GO

-- ====================================================================
-- 6) Stored procedures  (get_ = lectura/réplica ; post_/patch_ = escritura/primaria)
--    Conjunto base de las operaciones principales. Los demás siguen el
--    mismo patrón (get_ con filtros opcionales por uuid; post_/patch_ con
--    validación y SELECT 'codigo','mensaje').
-- ====================================================================

-- ---------- PACIENTE / DERECHOHABIENCIA ----------
CREATE OR ALTER PROCEDURE dbo.get_paciente
    @id_paciente INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.id_paciente, p.nombre, p.curp, p.fecha_nacimiento, p.sexo, p.fecha_sincronizacion
    FROM dbo.paciente_paciente p
    WHERE (@id_paciente IS NULL OR p.id_paciente = @id_paciente);
END
GO

CREATE OR ALTER PROCEDURE dbo.get_derechohabiencia
    @id_paciente INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT d.uuid, d.id_paciente, d.institucion, d.numero_afiliacion, d.estado, d.fecha_registro
    FROM dbo.paciente_derechohabiencia d
    WHERE d.id_paciente = @id_paciente;
END
GO

CREATE OR ALTER PROCEDURE dbo.post_derechohabiencia
    @id_paciente       INT,
    @institucion       VARCHAR(40),
    @numero_afiliacion VARCHAR(50) = NULL,
    @estado            VARCHAR(25) = 'PorVerificar',
    @empleado          UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.paciente_paciente WHERE id_paciente = @id_paciente)
    BEGIN SELECT '404' AS codigo, 'Paciente no encontrado' AS mensaje; RETURN; END
    DECLARE @idEmp INT = (SELECT id_empleado FROM dbo.rh_empleado WHERE uuid = @empleado);
    INSERT INTO dbo.paciente_derechohabiencia (id_paciente, institucion, numero_afiliacion, estado, id_empleado)
    VALUES (@id_paciente, @institucion, @numero_afiliacion, @estado, @idEmp);
    SELECT '201' AS codigo, 'Derechohabiencia registrada' AS mensaje;
END
GO

-- ---------- SOLICITUD ----------
CREATE OR ALTER PROCEDURE dbo.get_solicitudes
    @estado VARCHAR(15) = NULL,
    @uuid   UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.uuid, s.id_paciente, s.modulo_origen, s.servicio, s.motivo,
           pr.nombre AS prioridad, s.estado, e.uuid AS empleado_asignado,
           s.fecha_recepcion
    FROM dbo.ts_solicitud s
    INNER JOIN dbo.ts_prioridad pr ON s.id_prioridad = pr.id_prioridad
    LEFT  JOIN dbo.rh_empleado  e  ON s.id_empleado_asignado = e.id_empleado
    WHERE (@estado IS NULL OR s.estado = @estado)
      AND (@uuid   IS NULL OR s.uuid   = @uuid);
END
GO

CREATE OR ALTER PROCEDURE dbo.post_solicitud
    @id_paciente   INT,
    @modulo_origen VARCHAR(50),
    @servicio      VARCHAR(100) = NULL,
    @motivo        VARCHAR(500) = NULL,
    @prioridad     VARCHAR(20),
    @solicitante   VARCHAR(200) = NULL,
    @ubicacion     VARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.paciente_paciente WHERE id_paciente = @id_paciente)
    BEGIN SELECT '404' AS codigo, 'Paciente no encontrado' AS mensaje; RETURN; END
    DECLARE @idPrio INT = (SELECT id_prioridad FROM dbo.ts_prioridad WHERE nombre = @prioridad);
    IF @idPrio IS NULL
    BEGIN SELECT '400' AS codigo, 'Prioridad no válida' AS mensaje; RETURN; END
    INSERT INTO dbo.ts_solicitud (id_paciente, modulo_origen, servicio, motivo, id_prioridad, solicitante, ubicacion)
    VALUES (@id_paciente, @modulo_origen, @servicio, @motivo, @idPrio, @solicitante, @ubicacion);
    SELECT '201' AS codigo, 'Solicitud recibida' AS mensaje;
END
GO

CREATE OR ALTER PROCEDURE dbo.patch_solicitud
    @uuid     UNIQUEIDENTIFIER,
    @estado   VARCHAR(15) = NULL,
    @empleado UNIQUEIDENTIFIER = NULL,   -- trabajador social asignado
    @respuesta VARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.ts_solicitud WHERE uuid = @uuid)
    BEGIN SELECT '404' AS codigo, 'Solicitud no encontrada' AS mensaje; RETURN; END
    DECLARE @idEmp INT = (SELECT id_empleado FROM dbo.rh_empleado WHERE uuid = @empleado);
    UPDATE dbo.ts_solicitud
    SET estado               = COALESCE(@estado, estado),
        id_empleado_asignado = COALESCE(@idEmp, id_empleado_asignado),
        respuesta            = COALESCE(@respuesta, respuesta),
        fecha_respuesta      = CASE WHEN @estado IN ('Atendida','Rechazada','Redirigida') THEN SYSUTCDATETIME() ELSE fecha_respuesta END
    WHERE uuid = @uuid;
    SELECT '200' AS codigo, 'Solicitud actualizada' AS mensaje;
END
GO

-- ---------- CASO SOCIAL ----------
CREATE OR ALTER PROCEDURE dbo.get_casos_x_paciente
    @id_paciente INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.uuid, c.id_paciente, c.episodio, c.estado, c.es_medico_legal,
           e.uuid AS responsable, c.fecha_apertura, c.fecha_cierre
    FROM dbo.ts_caso_social c
    LEFT JOIN dbo.rh_empleado e ON c.id_empleado_responsable = e.id_empleado
    WHERE c.id_paciente = @id_paciente;
END
GO

CREATE OR ALTER PROCEDURE dbo.post_caso_social
    @id_paciente INT,
    @episodio    VARCHAR(30) = NULL,
    @origen      VARCHAR(50) = NULL,
    @empleado    UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.paciente_paciente WHERE id_paciente = @id_paciente)
    BEGIN SELECT '404' AS codigo, 'Paciente no encontrado' AS mensaje; RETURN; END
    -- RN-01: un solo caso abierto por paciente + episodio
    IF EXISTS (SELECT 1 FROM dbo.ts_caso_social
               WHERE id_paciente = @id_paciente AND ISNULL(episodio,'') = ISNULL(@episodio,'') AND estado = 'Abierto')
    BEGIN SELECT '409' AS codigo, 'Ya existe un caso abierto para ese episodio' AS mensaje; RETURN; END
    DECLARE @idEmp INT = (SELECT id_empleado FROM dbo.rh_empleado WHERE uuid = @empleado);
    INSERT INTO dbo.ts_caso_social (id_paciente, episodio, origen, id_empleado_responsable)
    VALUES (@id_paciente, @episodio, @origen, @idEmp);
    SELECT '201' AS codigo, 'Caso social abierto' AS mensaje;
END
GO

CREATE OR ALTER PROCEDURE dbo.patch_caso_social
    @uuid          UNIQUEIDENTIFIER,
    @estado        VARCHAR(10) = NULL,
    @motivo_cierre VARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.ts_caso_social WHERE uuid = @uuid)
    BEGIN SELECT '404' AS codigo, 'Caso no encontrado' AS mensaje; RETURN; END
    UPDATE dbo.ts_caso_social
    SET estado        = COALESCE(@estado, estado),
        motivo_cierre = COALESCE(@motivo_cierre, motivo_cierre),
        fecha_cierre  = CASE WHEN @estado = 'Cerrado' THEN SYSUTCDATETIME() ELSE fecha_cierre END
    WHERE uuid = @uuid;
    SELECT '200' AS codigo, 'Caso actualizado' AS mensaje;
END
GO

-- ---------- VALORACIÓN / ESTUDIO ----------
CREATE OR ALTER PROCEDURE dbo.post_valoracion
    @caso                   UNIQUEIDENTIFIER,
    @tipo                   VARCHAR(10),
    @condiciones_familiares VARCHAR(1000) = NULL,
    @condiciones_sociales   VARCHAR(1000) = NULL,
    @condiciones_culturales VARCHAR(500)  = NULL,
    @empleado               UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idCaso INT = (SELECT id_caso FROM dbo.ts_caso_social WHERE uuid = @caso);
    IF @idCaso IS NULL
    BEGIN SELECT '404' AS codigo, 'Caso no encontrado' AS mensaje; RETURN; END
    DECLARE @idEmp INT = (SELECT id_empleado FROM dbo.rh_empleado WHERE uuid = @empleado);
    INSERT INTO dbo.ts_valoracion (id_caso, tipo, condiciones_familiares, condiciones_sociales, condiciones_culturales, id_empleado)
    VALUES (@idCaso, @tipo, @condiciones_familiares, @condiciones_sociales, @condiciones_culturales, @idEmp);
    SELECT '201' AS codigo, 'Valoración registrada' AS mensaje;
END
GO

CREATE OR ALTER PROCEDURE dbo.post_estudio_socioeconomico
    @caso            UNIQUEIDENTIFIER,
    @nivel           VARCHAR(40),
    @ingreso_familiar DECIMAL(10,2) = NULL,
    @dependientes    INT = NULL,
    @vivienda        VARCHAR(200) = NULL,
    @ocupacion       VARCHAR(100) = NULL,
    @es_provisional  BIT = 0,
    @empleado        UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idCaso  INT = (SELECT id_caso  FROM dbo.ts_caso_social           WHERE uuid   = @caso);
    DECLARE @idNivel INT = (SELECT id_nivel FROM dbo.ts_nivel_socioeconomico  WHERE nombre = @nivel);
    IF @idCaso IS NULL  BEGIN SELECT '404' AS codigo, 'Caso no encontrado' AS mensaje; RETURN; END
    IF @idNivel IS NULL BEGIN SELECT '400' AS codigo, 'Nivel no válido' AS mensaje; RETURN; END
    -- el estudio vigente anterior pasa a histórico
    UPDATE dbo.ts_estudio_socioeconomico SET estado = 'Historico'
    WHERE id_caso = @idCaso AND estado = 'Vigente';
    INSERT INTO dbo.ts_estudio_socioeconomico (id_caso, id_nivel, ingreso_familiar, dependientes, vivienda, ocupacion, es_provisional, estado, id_empleado)
    VALUES (@idCaso, @idNivel, @ingreso_familiar, @dependientes, @vivienda, @ocupacion, @es_provisional,
            CASE WHEN @es_provisional = 1 THEN 'Provisional' ELSE 'Vigente' END, (SELECT id_empleado FROM dbo.rh_empleado WHERE uuid = @empleado));
    SELECT '201' AS codigo, 'Estudio socioeconómico registrado' AS mensaje;
END
GO

-- ---------- SERVICIO EXPUESTO: ESTATUS SOCIAL (CU-47) ----------
-- Lo consultan los demás módulos (lectura → réplica).
CREATE OR ALTER PROCEDURE dbo.get_estatus_social
    @id_paciente INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        c.uuid                                   AS caso,
        c.estado                                 AS estado_caso,
        resp.nombre                              AS responsable,
        niv.nombre                               AS nivel_socioeconomico,
        dh.institucion                           AS derechohabiencia_institucion,
        dh.estado                                AS derechohabiencia_estado,
        (SELECT COUNT(*) FROM dbo.ts_factor_riesgo fr
           INNER JOIN dbo.ts_valoracion v ON fr.id_valoracion = v.id_valoracion
           WHERE v.id_caso = c.id_caso)          AS banderas_riesgo,
        fam.nombre                               AS familiar_responsable
    FROM dbo.ts_caso_social c
    LEFT JOIN dbo.rh_empleado resp ON c.id_empleado_responsable = resp.id_empleado
    OUTER APPLY (SELECT TOP 1 id_nivel FROM dbo.ts_estudio_socioeconomico
                 WHERE id_caso = c.id_caso AND estado = 'Vigente' ORDER BY fecha DESC) e
    LEFT JOIN dbo.ts_nivel_socioeconomico niv ON e.id_nivel = niv.id_nivel
    OUTER APPLY (SELECT TOP 1 institucion, estado FROM dbo.paciente_derechohabiencia
                 WHERE id_paciente = c.id_paciente ORDER BY fecha_registro DESC) dh
    OUTER APPLY (SELECT TOP 1 nombre FROM dbo.paciente_familiar
                 WHERE id_paciente = c.id_paciente AND es_responsable = 1) fam
    WHERE c.id_paciente = @id_paciente AND c.estado = 'Abierto';
END
GO

-- ---------- RECURSOS HUMANOS ----------
CREATE OR ALTER PROCEDURE dbo.get_empleado
    @uuid UNIQUEIDENTIFIER = NULL,
    @id_area INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.uuid, e.nombre, e.curp, pu.nombre AS puesto, r.nombre AS rol,
           a.nombre AS area, e.estado, e.fecha_ingreso
    FROM dbo.rh_empleado e
    INNER JOIN dbo.rh_puesto pu ON e.id_puesto = pu.id_puesto
    INNER JOIN dbo.rh_rol    r  ON pu.id_rol   = r.id_rol
    INNER JOIN dbo.rh_area   a  ON e.id_area   = a.id_area
    WHERE (@uuid IS NULL OR e.uuid = @uuid)
      AND (@id_area IS NULL OR e.id_area = @id_area);
END
GO

-- RH-10: personal de un servicio/módulo (lo consumen los demás módulos)
CREATE OR ALTER PROCEDURE dbo.get_personal_x_modulo
    @area UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.uuid, e.nombre, pu.nombre AS puesto, r.nombre AS rol, e.estado
    FROM dbo.rh_empleado e
    INNER JOIN dbo.rh_area   a  ON e.id_area   = a.id_area
    INNER JOIN dbo.rh_puesto pu ON e.id_puesto = pu.id_puesto
    INNER JOIN dbo.rh_rol    r  ON pu.id_rol   = r.id_rol
    WHERE a.uuid = @area AND e.estado = 'Activo';
END
GO

CREATE OR ALTER PROCEDURE dbo.post_empleado
    @nombre        VARCHAR(200),
    @curp          VARCHAR(18) = NULL,
    @contacto      VARCHAR(150) = NULL,
    @puesto        VARCHAR(120),
    @area          VARCHAR(120),
    @tipo_contrato VARCHAR(50) = NULL,
    @fecha_ingreso DATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idPuesto INT = (SELECT id_puesto FROM dbo.rh_puesto WHERE nombre = @puesto);
    DECLARE @idArea   INT = (SELECT id_area   FROM dbo.rh_area   WHERE nombre = @area);
    IF @idPuesto IS NULL OR @idArea IS NULL
    BEGIN SELECT '400' AS codigo, 'Puesto o área no válidos' AS mensaje; RETURN; END
    INSERT INTO dbo.rh_empleado (nombre, curp, contacto, id_puesto, id_area, tipo_contrato, fecha_ingreso)
    VALUES (@nombre, @curp, @contacto, @idPuesto, @idArea, @tipo_contrato, @fecha_ingreso);
    SELECT '201' AS codigo, 'Empleado dado de alta' AS mensaje;
END
GO

CREATE OR ALTER PROCEDURE dbo.patch_empleado
    @uuid     UNIQUEIDENTIFIER,
    @contacto VARCHAR(150) = NULL,
    @puesto   VARCHAR(120) = NULL,
    @area     VARCHAR(120) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.rh_empleado WHERE uuid = @uuid)
    BEGIN SELECT '404' AS codigo, 'Empleado no encontrado' AS mensaje; RETURN; END
    DECLARE @idPuesto INT = (SELECT id_puesto FROM dbo.rh_puesto WHERE nombre = @puesto);
    DECLARE @idArea   INT = (SELECT id_area   FROM dbo.rh_area   WHERE nombre = @area);
    UPDATE dbo.rh_empleado
    SET contacto  = COALESCE(@contacto, contacto),
        id_puesto = COALESCE(@idPuesto, id_puesto),
        id_area   = COALESCE(@idArea, id_area)
    WHERE uuid = @uuid;
    SELECT '200' AS codigo, 'Empleado actualizado' AS mensaje;
END
GO

CREATE OR ALTER PROCEDURE dbo.post_baja_empleado
    @uuid   UNIQUEIDENTIFIER,
    @motivo VARCHAR(250) = NULL,
    @fecha_baja DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.rh_empleado WHERE uuid = @uuid)
    BEGIN SELECT '404' AS codigo, 'Empleado no encontrado' AS mensaje; RETURN; END
    UPDATE dbo.rh_empleado
    SET estado = 'Inactivo', fecha_baja = COALESCE(@fecha_baja, CAST(SYSUTCDATETIME() AS DATE))
    WHERE uuid = @uuid;
    SELECT '200' AS codigo, 'Empleado dado de baja' AS mensaje;
END
GO

CREATE OR ALTER PROCEDURE dbo.post_incidencia
    @empleado     UNIQUEIDENTIFIER,
    @tipo         VARCHAR(20),
    @fecha_inicio DATE,
    @fecha_fin    DATE,
    @motivo       VARCHAR(250) = NULL,
    @documento    VARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idEmp INT = (SELECT id_empleado FROM dbo.rh_empleado WHERE uuid = @empleado);
    IF @idEmp IS NULL
    BEGIN SELECT '404' AS codigo, 'Empleado no encontrado' AS mensaje; RETURN; END
    INSERT INTO dbo.rh_incidencia (id_empleado, tipo, fecha_inicio, fecha_fin, motivo, documento)
    VALUES (@idEmp, @tipo, @fecha_inicio, @fecha_fin, @motivo, @documento);
    SELECT '201' AS codigo, 'Incidencia registrada' AS mensaje;
END
GO

-- ====================================================================
-- 7) Usuario de aplicación (permisos mínimos: CRUD + EXECUTE)
-- ====================================================================
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'taih_app')
    CREATE LOGIN taih_app WITH PASSWORD = 'App_TAIH_2026!', CHECK_POLICY = OFF;
GO
USE TAIH_TrabajoSocial;
GO
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'taih_app')
    CREATE USER taih_app FOR LOGIN taih_app;
GO
ALTER ROLE db_datareader ADD MEMBER taih_app;
ALTER ROLE db_datawriter ADD MEMBER taih_app;
GRANT EXECUTE TO taih_app;
GO

PRINT 'Base de datos TAIH_TrabajoSocial creada correctamente.';
GO
