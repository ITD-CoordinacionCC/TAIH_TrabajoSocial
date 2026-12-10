-- ====================================================================
--  12-PRIMARY-solicitud-intervencion.sql  ·  CORRER EN LA PRIMARIA (1433)
--  Intake de solicitudes de intervención (Piso Hospitalario, Urgencias...).
--  Tabla + post (idempotente por folioReferencia) + get por folio.
--  Vive SOLO en la primaria: no está en la replicación y la leemos aquí mismo
--  (read-after-write para el estado). Idempotente.
-- ====================================================================
USE TAIH_TrabajoSocial;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Tabla ----------------------------------------------------------------
IF OBJECT_ID('dbo.ts_solicitud_intervencion', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.ts_solicitud_intervencion (
        id_solicitud           INT IDENTITY(1,1) PRIMARY KEY,
        folio_solicitud        VARCHAR(30)  NOT NULL,
        folio_referencia       VARCHAR(60)  NOT NULL,
        modulo_origen          VARCHAR(10)  NOT NULL,
        paciente_uuid          UNIQUEIDENTIFIER NULL,
        solicitante_uuid       UNIQUEIDENTIFIER NULL,
        tipo_intervencion      VARCHAR(40)  NOT NULL,
        motivo                 VARCHAR(500) NULL,
        prioridad              VARCHAR(10)  NOT NULL CONSTRAINT DF_solinterv_prio DEFAULT 'NORMAL',
        habitacion             VARCHAR(20)  NULL,
        cama                   VARCHAR(20)  NULL,
        estado                 VARCHAR(15)  NOT NULL CONSTRAINT DF_solinterv_estado DEFAULT 'PENDIENTE',
        trabajador_social_uuid UNIQUEIDENTIFIER NULL,
        observaciones          VARCHAR(500) NULL,
        fecha_atencion         DATETIME2 NULL,
        fecha_creacion         DATETIME2 NOT NULL CONSTRAINT DF_solinterv_fc DEFAULT SYSUTCDATETIME(),
        CONSTRAINT CK_solinterv_estado CHECK (estado IN ('PENDIENTE','EN_PROCESO','ATENDIDA','RECHAZADA')),
        -- idempotencia: un folioReferencia por módulo origen
        CONSTRAINT UQ_solinterv_ref UNIQUE (modulo_origen, folio_referencia),
        CONSTRAINT UQ_solinterv_folio UNIQUE (folio_solicitud)
    );
END
GO

-- POST (idempotente) ---------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.post_solicitud_intervencion
    @modulo_origen     VARCHAR(10),
    @folio_referencia  VARCHAR(60),
    @paciente_uuid     UNIQUEIDENTIFIER = NULL,
    @solicitante_uuid  UNIQUEIDENTIFIER = NULL,
    @tipo_intervencion VARCHAR(40),
    @motivo            VARCHAR(500) = NULL,
    @prioridad         VARCHAR(10)  = 'NORMAL',
    @habitacion        VARCHAR(20)  = NULL,
    @cama              VARCHAR(20)  = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @folio VARCHAR(30), @estado VARCHAR(15);

    -- ¿ya existe esa referencia de ese módulo? -> devolver la misma, 200
    SELECT @folio = folio_solicitud, @estado = estado
    FROM dbo.ts_solicitud_intervencion
    WHERE modulo_origen = @modulo_origen AND folio_referencia = @folio_referencia;

    IF @folio IS NOT NULL
    BEGIN
        SELECT '200' AS codigo, 'Solicitud ya existente' AS mensaje,
               @folio AS folio_solicitud, @estado AS estado, CAST(0 AS BIT) AS creada;
        RETURN;
    END

    BEGIN TRY
        INSERT INTO dbo.ts_solicitud_intervencion
            (folio_solicitud, folio_referencia, modulo_origen, paciente_uuid, solicitante_uuid,
             tipo_intervencion, motivo, prioridad, habitacion, cama, estado)
        VALUES ('(pendiente)', @folio_referencia, @modulo_origen, @paciente_uuid, @solicitante_uuid,
             @tipo_intervencion, @motivo, ISNULL(@prioridad, 'NORMAL'), @habitacion, @cama, 'PENDIENTE');

        DECLARE @id INT = SCOPE_IDENTITY();
        SET @folio = 'TS-SI-' + CONVERT(VARCHAR(4), YEAR(SYSUTCDATETIME()))
                     + '-' + RIGHT('000000' + CAST(@id AS VARCHAR(6)), 6);
        UPDATE dbo.ts_solicitud_intervencion SET folio_solicitud = @folio WHERE id_solicitud = @id;

        SELECT '201' AS codigo, 'Solicitud creada' AS mensaje,
               @folio AS folio_solicitud, 'PENDIENTE' AS estado, CAST(1 AS BIT) AS creada;
    END TRY
    BEGIN CATCH
        -- carrera: alguien insertó la misma referencia al mismo tiempo -> devolver la existente, 200
        IF ERROR_NUMBER() IN (2601, 2627)
        BEGIN
            SELECT @folio = folio_solicitud, @estado = estado
            FROM dbo.ts_solicitud_intervencion
            WHERE modulo_origen = @modulo_origen AND folio_referencia = @folio_referencia;

            SELECT '200' AS codigo, 'Solicitud ya existente' AS mensaje,
                   @folio AS folio_solicitud, @estado AS estado, CAST(0 AS BIT) AS creada;
        END
        ELSE
            SELECT '500' AS codigo, ERROR_MESSAGE() AS mensaje,
                   CAST(NULL AS VARCHAR(30)) AS folio_solicitud,
                   CAST(NULL AS VARCHAR(15)) AS estado, CAST(0 AS BIT) AS creada;
    END CATCH
END
GO

-- GET por folio --------------------------------------------------------
CREATE OR ALTER PROCEDURE dbo.get_solicitud_intervencion_x_folio
    @folio VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT folio_solicitud, folio_referencia, modulo_origen, paciente_uuid, solicitante_uuid,
           tipo_intervencion, motivo, prioridad, habitacion, cama, estado,
           trabajador_social_uuid, observaciones, fecha_atencion, fecha_creacion
    FROM dbo.ts_solicitud_intervencion
    WHERE folio_solicitud = @folio;
END
GO

PRINT 'Solicitudes de intervención listas (tabla + post + get).';
GO
