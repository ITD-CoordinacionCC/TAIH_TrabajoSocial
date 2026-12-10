-- ====================================================================
--  08-PRIMARY-integracion.sql   ·  CORRER EN LA PRIMARIA (1433)
--  Amplía derechohabiencia (contrato Expediente) y agrega post_canalizacion.
--  Se replica solo a la réplica (DDL ON). Idempotente.
-- ====================================================================
USE TAIH_TrabajoSocial;
GO

IF COL_LENGTH('dbo.paciente_derechohabiencia','tipo') IS NULL
    ALTER TABLE dbo.paciente_derechohabiencia ADD tipo VARCHAR(20) NULL;   -- TITULAR / PENSIONADO / BENEFICIARIO
GO
IF COL_LENGTH('dbo.paciente_derechohabiencia','vigente_hasta') IS NULL
    ALTER TABLE dbo.paciente_derechohabiencia ADD vigente_hasta DATE NULL;
GO
IF COL_LENGTH('dbo.paciente_derechohabiencia','clinica_adscripcion') IS NULL
    ALTER TABLE dbo.paciente_derechohabiencia ADD clinica_adscripcion VARCHAR(100) NULL;
GO

-- ENV-002 (Consulta Externa): recibir una canalización -> crea una solicitud y devuelve folio.
CREATE OR ALTER PROCEDURE dbo.post_canalizacion
    @clave_paciente  UNIQUEIDENTIFIER,
    @servicio_origen VARCHAR(50),
    @motivo          VARCHAR(500) = NULL,
    @prioridad       VARCHAR(20)  = NULL      -- ORDINARIA / PREFERENTE / URGENTE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idPac INT = (SELECT id_paciente FROM dbo.paciente_paciente WHERE uuid_expediente = @clave_paciente);
    IF @idPac IS NULL BEGIN SELECT '404' AS codigo, 'Paciente no encontrado' AS mensaje; RETURN; END

    DECLARE @prio VARCHAR(20) = CASE @prioridad
        WHEN 'URGENTE' THEN 'Urgente' WHEN 'PREFERENTE' THEN 'Alta' ELSE 'Normal' END;
    DECLARE @idPrio INT = (SELECT id_prioridad FROM dbo.ts_prioridad WHERE nombre = @prio);

    DECLARE @nuevo UNIQUEIDENTIFIER = NEWID();
    INSERT INTO dbo.ts_solicitud (uuid, id_paciente, modulo_origen, motivo, id_prioridad)
    VALUES (@nuevo, @idPac, @servicio_origen, @motivo, @idPrio);

    SELECT '201' AS codigo, 'Canalizacion recibida' AS mensaje, @nuevo AS folio;
END
GO
