-- ====================================================================
--  14-PRIMARY-avisos-externos.sql  ·  CORRER EN LA PRIMARIA (1433)
--  Intake de avisos de otros módulos (Urgencias, etc.): POST /api/externa/v1/avisos.
--  Idempotente por claveOrigen (mismo claveOrigen -> mismo folio, 200). Vive en la primaria.
-- ====================================================================
USE TAIH_TrabajoSocial;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID('dbo.ts_aviso_externo', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.ts_aviso_externo (
        id_aviso                INT IDENTITY(1,1) PRIMARY KEY,
        folio_aviso             VARCHAR(30)  NOT NULL,
        clave_origen            UNIQUEIDENTIFIER NOT NULL,   -- idempotencia (uuid del emisor)
        modulo_origen           VARCHAR(10)  NOT NULL,
        folio_referencia        VARCHAR(60)  NULL,
        tipo_aviso              VARCHAR(40)  NOT NULL,
        paciente_uuid           UNIQUEIDENTIFIER NULL,       -- null si no está identificado
        motivo                  VARCHAR(60)  NULL,           -- p.ej. NO_VIGENTE / NO_REGISTRADO
        descripcion             VARCHAR(1000) NULL,
        personal_uuid           UNIQUEIDENTIFIER NULL,
        fecha_aviso             DATETIME2 NULL,
        fecha_defuncion         DATETIME2 NULL,              -- solo DEFUNCION
        requiere_ministerio_publico BIT NULL,                -- solo CASO_MEDICO_LEGAL
        estado                  VARCHAR(15)  NOT NULL CONSTRAINT DF_aviso_estado DEFAULT 'RECIBIDO',
        fecha_creacion          DATETIME2 NOT NULL CONSTRAINT DF_aviso_fc DEFAULT SYSUTCDATETIME(),
        CONSTRAINT UQ_aviso_clave  UNIQUE (modulo_origen, clave_origen),
        CONSTRAINT UQ_aviso_folio  UNIQUE (folio_aviso)
    );
END
GO

CREATE OR ALTER PROCEDURE dbo.post_aviso_externo
    @modulo_origen    VARCHAR(10),
    @clave_origen     UNIQUEIDENTIFIER,
    @folio_referencia VARCHAR(60)  = NULL,
    @tipo_aviso       VARCHAR(40),
    @paciente_uuid    UNIQUEIDENTIFIER = NULL,
    @motivo           VARCHAR(60)  = NULL,
    @descripcion      VARCHAR(1000) = NULL,
    @personal_uuid    UNIQUEIDENTIFIER = NULL,
    @fecha_aviso      DATETIME2 = NULL,
    @fecha_defuncion  DATETIME2 = NULL,
    @requiere_mp      BIT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @folio VARCHAR(30), @estado VARCHAR(15);

    -- idempotencia: mismo (modulo, claveOrigen) -> devolver el existente con 200
    SELECT @folio = folio_aviso, @estado = estado
    FROM dbo.ts_aviso_externo
    WHERE modulo_origen = @modulo_origen AND clave_origen = @clave_origen;

    IF @folio IS NOT NULL
    BEGIN
        SELECT '200' AS codigo, 'Aviso ya existente' AS mensaje,
               @folio AS folio_aviso, @estado AS estado, CAST(0 AS BIT) AS creada;
        RETURN;
    END

    BEGIN TRY
        INSERT INTO dbo.ts_aviso_externo
            (folio_aviso, clave_origen, modulo_origen, folio_referencia, tipo_aviso, paciente_uuid,
             motivo, descripcion, personal_uuid, fecha_aviso, fecha_defuncion, requiere_ministerio_publico, estado)
        VALUES ('(pendiente)', @clave_origen, @modulo_origen, @folio_referencia, @tipo_aviso, @paciente_uuid,
             @motivo, @descripcion, @personal_uuid, @fecha_aviso, @fecha_defuncion, @requiere_mp, 'RECIBIDO');

        DECLARE @id INT = SCOPE_IDENTITY();
        SET @folio = 'TS-AV-' + CONVERT(VARCHAR(4), YEAR(SYSUTCDATETIME()))
                     + '-' + RIGHT('000000' + CAST(@id AS VARCHAR(6)), 6);
        UPDATE dbo.ts_aviso_externo SET folio_aviso = @folio WHERE id_aviso = @id;

        SELECT '201' AS codigo, 'Aviso recibido' AS mensaje,
               @folio AS folio_aviso, 'RECIBIDO' AS estado, CAST(1 AS BIT) AS creada;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() IN (2601, 2627)   -- carrera con el mismo claveOrigen
        BEGIN
            SELECT @folio = folio_aviso, @estado = estado
            FROM dbo.ts_aviso_externo
            WHERE modulo_origen = @modulo_origen AND clave_origen = @clave_origen;

            SELECT '200' AS codigo, 'Aviso ya existente' AS mensaje,
                   @folio AS folio_aviso, @estado AS estado, CAST(0 AS BIT) AS creada;
        END
        ELSE
            SELECT '500' AS codigo, ERROR_MESSAGE() AS mensaje,
                   CAST(NULL AS VARCHAR(30)) AS folio_aviso,
                   CAST(NULL AS VARCHAR(15)) AS estado, CAST(0 AS BIT) AS creada;
    END CATCH
END
GO

PRINT 'Avisos externos listos (tabla + post idempotente).';
GO
