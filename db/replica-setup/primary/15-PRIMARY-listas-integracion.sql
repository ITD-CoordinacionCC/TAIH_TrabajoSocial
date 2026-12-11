-- ====================================================================
--  15-PRIMARY-listas-integracion.sql  ·  CORRER EN LA PRIMARIA (1433)
--  Listas para las bandejas del frontend: solicitudes de intervención y avisos.
--  Viven en la primaria (igual que sus tablas). Idempotente (CREATE OR ALTER).
-- ====================================================================
USE TAIH_TrabajoSocial;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.get_solicitudes_intervencion
    @estado VARCHAR(15) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT folio_solicitud, folio_referencia, modulo_origen, paciente_uuid, solicitante_uuid,
           tipo_intervencion, motivo, prioridad, habitacion, cama, estado,
           trabajador_social_uuid, observaciones, fecha_atencion, fecha_creacion
    FROM dbo.ts_solicitud_intervencion
    WHERE (@estado IS NULL OR estado = @estado)
    ORDER BY fecha_creacion DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.get_avisos_externos
    @tipo VARCHAR(40) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT folio_aviso, clave_origen, modulo_origen, folio_referencia, tipo_aviso, paciente_uuid,
           motivo, descripcion, personal_uuid, fecha_aviso, fecha_defuncion,
           requiere_ministerio_publico, estado, fecha_creacion
    FROM dbo.ts_aviso_externo
    WHERE (@tipo IS NULL OR tipo_aviso = @tipo)
    ORDER BY fecha_creacion DESC;
END
GO

PRINT 'Listas de integración listas (get_solicitudes_intervencion, get_avisos_externos).';
GO
