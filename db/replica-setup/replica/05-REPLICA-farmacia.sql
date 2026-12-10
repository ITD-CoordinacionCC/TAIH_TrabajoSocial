-- ====================================================================
--  05-REPLICA-farmacia.sql   ·  CORRER EN LA REPLICA (1434)
--  SP de lectura que consume Farmacia: derechohabiencia por UUID de paciente,
--  con el estudio socioeconómico vigente (folio) y su vencimiento.
--  Dale unos segundos tras correr el 04 (para que la columna se replique).
-- ====================================================================
USE TAIH_TrabajoSocial;
GO

CREATE OR ALTER PROCEDURE dbo.get_derechohabiencia_x_uuid
    @uuid_expediente UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idPac INT = (SELECT id_paciente FROM dbo.paciente_paciente WHERE uuid_expediente = @uuid_expediente);
    IF @idPac IS NULL RETURN;   -- no encontrado -> vacío (la API responde 404)

    -- última derechohabiencia registrada del paciente
    DECLARE @idDh INT = (SELECT TOP 1 id_derechohabiencia FROM dbo.paciente_derechohabiencia
                         WHERE id_paciente = @idPac ORDER BY fecha_registro DESC);

    -- último estudio vigente/provisional del paciente (vía sus casos) = "cédula" + vencimiento
    DECLARE @estUuid UNIQUEIDENTIFIER, @estVenc DATE;
    SELECT TOP 1 @estUuid = e.uuid, @estVenc = e.fecha_vencimiento
    FROM dbo.ts_estudio_socioeconomico e
    INNER JOIN dbo.ts_caso_social c ON e.id_caso = c.id_caso
    WHERE c.id_paciente = @idPac AND e.estado IN ('Vigente','Provisional')
    ORDER BY e.fecha DESC;

    SELECT
        @uuid_expediente                   AS PacienteId,
        d.institucion                      AS Institucion,
        d.numero_afiliacion                AS NumeroAfiliacion,
        d.estado                           AS Estado,
        @estUuid                           AS EstudioSocioeconomicoId,
        CONVERT(VARCHAR(10), @estVenc, 23) AS FechaVencimiento
    FROM dbo.paciente_derechohabiencia d
    WHERE d.id_derechohabiencia = @idDh;
END
GO
