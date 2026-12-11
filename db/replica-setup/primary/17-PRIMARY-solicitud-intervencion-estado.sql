-- ====================================================================
--  17-PRIMARY-solicitud-intervencion-estado.sql  ·  CORRER EN LA PRIMARIA
--  #3: Trabajo Social cambia el estado de una solicitud de intervención
--      (atender / poner en proceso / rechazar) + trabajador social + observaciones.
--  La tabla ts_solicitud_intervencion vive SOLO en la primaria (no replicada),
--  así que este SP de escritura va aquí y se lee aquí mismo (read-after-write).
-- ====================================================================
USE TAIH_TrabajoSocial;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.patch_solicitud_intervencion_estado
    @folio                  VARCHAR(30),
    @estado                 VARCHAR(15),
    @trabajador_social_uuid UNIQUEIDENTIFIER = NULL,
    @observaciones          VARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Estado válido (mismo CHECK de la tabla).
    IF @estado NOT IN ('PENDIENTE','EN_PROCESO','ATENDIDA','RECHAZADA')
    BEGIN
        SELECT '400' AS codigo, 'estado inválido (PENDIENTE/EN_PROCESO/ATENDIDA/RECHAZADA)' AS mensaje,
               CAST(NULL AS VARCHAR(30)) AS folio_solicitud, CAST(NULL AS VARCHAR(15)) AS estado, CAST(0 AS BIT) AS creada;
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.ts_solicitud_intervencion WHERE folio_solicitud = @folio)
    BEGIN
        SELECT '404' AS codigo, 'Solicitud no encontrada' AS mensaje,
               @folio AS folio_solicitud, CAST(NULL AS VARCHAR(15)) AS estado, CAST(0 AS BIT) AS creada;
        RETURN;
    END

    UPDATE dbo.ts_solicitud_intervencion
       SET estado                 = @estado,
           trabajador_social_uuid = ISNULL(@trabajador_social_uuid, trabajador_social_uuid),
           observaciones          = ISNULL(@observaciones, observaciones),
           -- al atender o rechazar sellamos la fecha de atención
           fecha_atencion         = CASE WHEN @estado IN ('ATENDIDA','RECHAZADA')
                                         THEN SYSUTCDATETIME() ELSE fecha_atencion END
     WHERE folio_solicitud = @folio;

    SELECT '200' AS codigo, 'Estado actualizado' AS mensaje,
           @folio AS folio_solicitud, @estado AS estado, CAST(0 AS BIT) AS creada;
END
GO

PRINT 'patch_solicitud_intervencion_estado listo.';
GO
