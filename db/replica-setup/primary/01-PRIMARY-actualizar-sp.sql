-- ====================================================================
--  01-PRIMARY-actualizar-sp.sql   ·  CORRER EN LA PRIMARIA (1433)
--  Va en db/replica-setup/primary/
-- ====================================================================
USE TAIH_TrabajoSocial;
GO

-- CU-10/11 (RN-06): estudio provisional con vencimiento 72h; el anterior pasa a Historico.
CREATE OR ALTER PROCEDURE dbo.post_estudio_socioeconomico
    @caso UNIQUEIDENTIFIER, @nivel VARCHAR(40), @ingreso_familiar DECIMAL(10,2) = NULL,
    @dependientes INT = NULL, @vivienda VARCHAR(200) = NULL, @ocupacion VARCHAR(100) = NULL,
    @es_provisional BIT = 0, @empleado UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idCaso INT = (SELECT id_caso FROM dbo.ts_caso_social WHERE uuid = @caso);
    DECLARE @idNivel INT = (SELECT id_nivel FROM dbo.ts_nivel_socioeconomico WHERE nombre = @nivel);
    IF @idCaso IS NULL  BEGIN SELECT '404' AS codigo, 'Caso no encontrado' AS mensaje; RETURN; END
    IF @idNivel IS NULL BEGIN SELECT '400' AS codigo, 'Nivel no valido'   AS mensaje; RETURN; END
    UPDATE dbo.ts_estudio_socioeconomico SET estado = 'Historico'
    WHERE id_caso = @idCaso AND estado IN ('Vigente','Provisional');
    DECLARE @venc DATE = CASE WHEN @es_provisional = 1 THEN CAST(DATEADD(HOUR,72,SYSUTCDATETIME()) AS DATE) END;
    INSERT INTO dbo.ts_estudio_socioeconomico
        (id_caso, id_nivel, ingreso_familiar, dependientes, vivienda, ocupacion, es_provisional, fecha_vencimiento, estado, id_empleado)
    VALUES (@idCaso, @idNivel, @ingreso_familiar, @dependientes, @vivienda, @ocupacion, @es_provisional, @venc,
            CASE WHEN @es_provisional = 1 THEN 'Provisional' ELSE 'Vigente' END,
            (SELECT id_empleado FROM dbo.rh_empleado WHERE uuid = @empleado));
    SELECT '201' AS codigo, 'Estudio socioeconomico registrado' AS mensaje;
END
GO

-- ---------- CU-06: BANDEJA DE TRABAJO (RN-05) ----------
CREATE OR ALTER PROCEDURE dbo.get_bandeja_x_empleado
    @empleado UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idEmp INT = (SELECT id_empleado FROM dbo.rh_empleado WHERE uuid = @empleado);
    SELECT s.uuid, s.id_paciente, s.modulo_origen, s.servicio, s.motivo,
           pr.nombre AS prioridad, s.estado, e.uuid AS empleado_asignado, s.fecha_recepcion
    FROM dbo.ts_solicitud s
    INNER JOIN dbo.ts_prioridad pr ON s.id_prioridad = pr.id_prioridad
    LEFT  JOIN dbo.rh_empleado  e  ON s.id_empleado_asignado = e.id_empleado
    WHERE s.id_empleado_asignado = @idEmp AND s.estado IN ('Asignada','EnAtencion')
    ORDER BY CASE pr.nombre WHEN 'Urgente' THEN 1 WHEN 'Alta' THEN 2 ELSE 3 END, s.fecha_recepcion;
END
GO
-- ---------- CU-14: HISTORIAL DEL CASO (timeline unificado) ----------
CREATE OR ALTER PROCEDURE dbo.get_historial_x_caso
    @caso UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idCaso INT = (SELECT id_caso FROM dbo.ts_caso_social WHERE uuid = @caso);
    IF @idCaso IS NULL RETURN;
    SELECT fecha, tipo, detalle FROM (
        SELECT c.fecha_apertura AS fecha, 'Apertura de caso' AS tipo,
               CONCAT('Episodio: ', ISNULL(c.episodio,'-'), ' - Origen: ', ISNULL(c.origen,'-')) AS detalle
        FROM dbo.ts_caso_social c WHERE c.id_caso = @idCaso
        UNION ALL
        SELECT c.fecha_cierre, 'Cierre de caso', CONCAT('Motivo: ', ISNULL(c.motivo_cierre,'-'))
        FROM dbo.ts_caso_social c WHERE c.id_caso = @idCaso AND c.fecha_cierre IS NOT NULL
        UNION ALL
        SELECT v.fecha, 'Valoracion', CONCAT('Tipo: ', v.tipo)
        FROM dbo.ts_valoracion v WHERE v.id_caso = @idCaso
        UNION ALL
        SELECT e.fecha, 'Estudio socioeconomico', CONCAT('Estado: ', e.estado)
        FROM dbo.ts_estudio_socioeconomico e WHERE e.id_caso = @idCaso
        UNION ALL
        SELECT o.fecha, 'Orientacion', ISNULL(o.tema,'-')
        FROM dbo.ts_orientacion o WHERE o.id_caso = @idCaso
    ) h
    ORDER BY h.fecha;
END
GO

-- ---------- CU-44: ESTADO DEL EGRESO SOCIAL (por paciente) ----------
CREATE OR ALTER PROCEDURE dbo.get_estado_egreso_x_paciente
    @id_paciente INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 1 c.id_paciente, pe.uuid, pe.estado, pe.pendientes, pe.fecha_probable_alta
    FROM dbo.ts_plan_egreso pe
    INNER JOIN dbo.ts_caso_social c ON pe.id_caso = c.id_caso
    WHERE c.id_paciente = @id_paciente
    ORDER BY pe.fecha DESC;
END
GO
