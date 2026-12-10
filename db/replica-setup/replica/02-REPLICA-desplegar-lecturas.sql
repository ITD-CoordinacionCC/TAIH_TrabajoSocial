-- ====================================================================
--  02-REPLICA-desplegar-lecturas.sql   ·  CORRER EN LA REPLICA (1434)
--  Va en db/replica-setup/replica/
--  La replicacion solo copia TABLAS: aqui creamos el usuario de la app
--  y TODOS los stored procedures de lectura (get_). Idempotente.
-- ====================================================================
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'taih_app')
    CREATE LOGIN taih_app WITH PASSWORD = 'App_TAIH_2026!', CHECK_POLICY = OFF;
GO
USE TAIH_TrabajoSocial;
GO
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'taih_app')
    CREATE USER taih_app FOR LOGIN taih_app;
ELSE
    ALTER USER taih_app WITH LOGIN = taih_app;
GO
ALTER ROLE db_datareader ADD MEMBER taih_app;
ALTER ROLE db_datawriter ADD MEMBER taih_app;
GRANT EXECUTE TO taih_app;
GO

USE TAIH_TrabajoSocial;
GO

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
