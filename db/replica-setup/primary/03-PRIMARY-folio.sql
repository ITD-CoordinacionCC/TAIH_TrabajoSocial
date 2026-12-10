-- ====================================================================
--  03-PRIMARY-folio.sql   ·  CORRER EN LA PRIMARIA (1433)
--  Hace que los POST que crean un registro devuelvan su uuid (folio),
--  para que el que lo crea (otro módulo) lo guarde y consulte después.
--  Solo primaria: son SP de escritura. Idempotente (CREATE OR ALTER).
-- ====================================================================
USE TAIH_TrabajoSocial;
GO

-- CU-01: ahora regresa el folio (uuid) de la solicitud creada.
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
    BEGIN SELECT '400' AS codigo, 'Prioridad no valida' AS mensaje; RETURN; END
    DECLARE @nuevo UNIQUEIDENTIFIER = NEWID();
    INSERT INTO dbo.ts_solicitud (uuid, id_paciente, modulo_origen, servicio, motivo, id_prioridad, solicitante, ubicacion)
    VALUES (@nuevo, @id_paciente, @modulo_origen, @servicio, @motivo, @idPrio, @solicitante, @ubicacion);
    SELECT '201' AS codigo, 'Solicitud recibida' AS mensaje, @nuevo AS folio;
END
GO

-- CU-05: ahora regresa el folio (uuid) del caso abierto (ya no necesitas un GET extra).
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
    IF EXISTS (SELECT 1 FROM dbo.ts_caso_social
               WHERE id_paciente = @id_paciente AND ISNULL(episodio,'') = ISNULL(@episodio,'') AND estado = 'Abierto')
    BEGIN SELECT '409' AS codigo, 'Ya existe un caso abierto para ese episodio' AS mensaje; RETURN; END
    DECLARE @idEmp INT = (SELECT id_empleado FROM dbo.rh_empleado WHERE uuid = @empleado);
    DECLARE @nuevo UNIQUEIDENTIFIER = NEWID();
    INSERT INTO dbo.ts_caso_social (uuid, id_paciente, episodio, origen, id_empleado_responsable)
    VALUES (@nuevo, @id_paciente, @episodio, @origen, @idEmp);
    SELECT '201' AS codigo, 'Caso social abierto' AS mensaje, @nuevo AS folio;
END
GO
