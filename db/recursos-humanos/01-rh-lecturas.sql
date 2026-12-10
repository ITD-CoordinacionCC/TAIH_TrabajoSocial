-- ====================================================================
--  01-rh-lecturas.sql  ·  Persona 3: Recursos Humanos + Integración
--  CORRER EN LA PRIMARIA Y EN LA RÉPLICA (después de init.sql y, en la
--  réplica, después de 02-REPLICA-desplegar-lecturas.sql).
--  La replicación solo copia TABLAS; los SP de lectura (get_) deben
--  existir en la réplica porque ahí los ejecutan los Query handlers.
--  Convenciones: idempotente (CREATE OR ALTER), WITH (NOLOCK), sin
--  SELECT *, se expone el uuid público y nunca el id interno.
-- ====================================================================
USE TAIH_TrabajoSocial;
GO

-- ---------- RH-01 / RH-11: expediente y datos de un empleado ----------
CREATE OR ALTER PROCEDURE dbo.get_empleado
    @uuid   UNIQUEIDENTIFIER = NULL,
    @area   UNIQUEIDENTIFIER = NULL,
    @estado VARCHAR(10)      = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.uuid, e.nombre, e.curp, e.contacto,
           pu.uuid AS puesto_uuid, pu.nombre AS puesto, r.nombre AS rol,
           a.uuid  AS area_uuid,   a.nombre  AS area,
           e.especialidad, e.cedula_profesional,
           e.tipo_contrato, e.fecha_ingreso, e.fecha_baja, e.estado
    FROM dbo.rh_empleado e WITH (NOLOCK)
    INNER JOIN dbo.rh_puesto pu WITH (NOLOCK) ON e.id_puesto = pu.id_puesto
    INNER JOIN dbo.rh_rol    r  WITH (NOLOCK) ON pu.id_rol   = r.id_rol
    INNER JOIN dbo.rh_area   a  WITH (NOLOCK) ON e.id_area   = a.id_area
    WHERE (@uuid   IS NULL OR e.uuid   = @uuid)
      AND (@area   IS NULL OR a.uuid   = @area)
      AND (@estado IS NULL OR e.estado = @estado)
    ORDER BY e.nombre;
END
GO

-- ---------- RH-10: personal activo de un servicio/módulo ----------
CREATE OR ALTER PROCEDURE dbo.get_personal_x_modulo
    @area UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.uuid, e.nombre, pu.nombre AS puesto, r.nombre AS rol, e.estado
    FROM dbo.rh_empleado e WITH (NOLOCK)
    INNER JOIN dbo.rh_area   a  WITH (NOLOCK) ON e.id_area   = a.id_area
    INNER JOIN dbo.rh_puesto pu WITH (NOLOCK) ON e.id_puesto = pu.id_puesto
    INNER JOIN dbo.rh_rol    r  WITH (NOLOCK) ON pu.id_rol   = r.id_rol
    WHERE a.uuid = @area AND e.estado = 'Activo'
    ORDER BY e.nombre;
END
GO

-- ---------- QX-05: validar una persona del personal (servicio para Quirófano) ----------
-- Turno: el asignado para hoy; si no tiene, el más reciente.
CREATE OR ALTER PROCEDURE dbo.get_personal_x_uuid
    @uuid UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.uuid               AS personal_uuid,
           e.nombre             AS nombre_completo,
           pu.nombre            AS puesto,
           e.especialidad,
           e.cedula_profesional,
           tur.turno,
           CAST(CASE WHEN e.estado = 'Activo' THEN 1 ELSE 0 END AS BIT) AS activo
    FROM dbo.rh_empleado e WITH (NOLOCK)
    INNER JOIN dbo.rh_puesto pu WITH (NOLOCK) ON e.id_puesto = pu.id_puesto
    OUTER APPLY (SELECT TOP 1 t.nombre AS turno
                 FROM dbo.rh_asignacion_turno at WITH (NOLOCK)
                 INNER JOIN dbo.rh_turno t WITH (NOLOCK) ON at.id_turno = t.id_turno
                 WHERE at.id_empleado = e.id_empleado
                 ORDER BY CASE WHEN at.fecha = CAST(SYSUTCDATETIME() AS DATE) THEN 0 ELSE 1 END,
                          at.fecha DESC) tur
    WHERE e.uuid = @uuid;
END
GO

-- ---------- RH-12: validar que un usuario es personal activo ----------
CREATE OR ALTER PROCEDURE dbo.get_validar_personal
    @empleado UNIQUEIDENTIFIER,
    @area     UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.uuid, e.nombre, r.nombre AS rol, a.uuid AS area_uuid, a.nombre AS area,
           CAST(CASE WHEN e.estado = 'Activo' THEN 1 ELSE 0 END AS BIT)                   AS es_activo,
           CAST(CASE WHEN @area IS NULL OR a.uuid = @area THEN 1 ELSE 0 END AS BIT)        AS pertenece_area
    FROM dbo.rh_empleado e WITH (NOLOCK)
    INNER JOIN dbo.rh_puesto pu WITH (NOLOCK) ON e.id_puesto = pu.id_puesto
    INNER JOIN dbo.rh_rol    r  WITH (NOLOCK) ON pu.id_rol   = r.id_rol
    INNER JOIN dbo.rh_area   a  WITH (NOLOCK) ON e.id_area   = a.id_area
    WHERE e.uuid = @empleado;
END
GO

-- ---------- RH-03: áreas / servicios y organigrama ----------
CREATE OR ALTER PROCEDURE dbo.get_areas
    @uuid   UNIQUEIDENTIFIER = NULL,
    @activa BIT              = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT a.uuid, a.nombre, a.tipo,
           padre.uuid  AS area_padre_uuid, padre.nombre AS area_padre,
           jefe.uuid   AS jefe_uuid,       jefe.nombre  AS jefe,
           a.activa,
           (SELECT COUNT(1) FROM dbo.rh_empleado x WITH (NOLOCK)
             WHERE x.id_area = a.id_area AND x.estado = 'Activo') AS personal_activo
    FROM dbo.rh_area a WITH (NOLOCK)
    LEFT JOIN dbo.rh_area     padre WITH (NOLOCK) ON a.id_area_padre    = padre.id_area
    LEFT JOIN dbo.rh_empleado jefe  WITH (NOLOCK) ON a.id_jefe_empleado = jefe.id_empleado
    WHERE (@uuid   IS NULL OR a.uuid   = @uuid)
      AND (@activa IS NULL OR a.activa = @activa)
    ORDER BY a.nombre;
END
GO

-- ---------- RH-02: puestos y plazas ----------
CREATE OR ALTER PROCEDURE dbo.get_puestos
    @activo BIT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT pu.uuid, pu.nombre, r.nombre AS rol, pu.descripcion, pu.activo,
           (SELECT COUNT(1) FROM dbo.rh_plaza p WITH (NOLOCK) WHERE p.id_puesto = pu.id_puesto)                    AS plazas_totales,
           (SELECT COUNT(1) FROM dbo.rh_plaza p WITH (NOLOCK) WHERE p.id_puesto = pu.id_puesto AND p.ocupada = 0) AS plazas_libres
    FROM dbo.rh_puesto pu WITH (NOLOCK)
    INNER JOIN dbo.rh_rol r WITH (NOLOCK) ON pu.id_rol = r.id_rol
    WHERE (@activo IS NULL OR pu.activo = @activo)
    ORDER BY pu.nombre;
END
GO

CREATE OR ALTER PROCEDURE dbo.get_plazas
    @puesto UNIQUEIDENTIFIER = NULL,
    @area   UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT pu.uuid AS puesto_uuid, pu.nombre AS puesto,
           a.uuid  AS area_uuid,   a.nombre  AS area,
           COUNT(1)                                     AS total,
           SUM(CASE WHEN p.ocupada = 1 THEN 1 ELSE 0 END) AS ocupadas,
           SUM(CASE WHEN p.ocupada = 0 THEN 1 ELSE 0 END) AS libres
    FROM dbo.rh_plaza p WITH (NOLOCK)
    INNER JOIN dbo.rh_puesto pu WITH (NOLOCK) ON p.id_puesto = pu.id_puesto
    INNER JOIN dbo.rh_area   a  WITH (NOLOCK) ON p.id_area   = a.id_area
    WHERE (@puesto IS NULL OR pu.uuid = @puesto)
      AND (@area   IS NULL OR a.uuid  = @area)
    GROUP BY pu.uuid, pu.nombre, a.uuid, a.nombre
    ORDER BY a.nombre, pu.nombre;
END
GO

-- ---------- Roles y roles por módulo (los consulta cada equipo) ----------
CREATE OR ALTER PROCEDURE dbo.get_roles
AS
BEGIN
    SET NOCOUNT ON;
    SELECT r.nombre, r.descripcion
    FROM dbo.rh_rol r WITH (NOLOCK)
    ORDER BY r.nombre;
END
GO

CREATE OR ALTER PROCEDURE dbo.get_roles_x_modulo
    @area UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT a.uuid AS area_uuid, a.nombre AS area, r.nombre AS rol
    FROM dbo.rh_rol_por_modulo rm WITH (NOLOCK)
    INNER JOIN dbo.rh_area a WITH (NOLOCK) ON rm.id_area = a.id_area
    INNER JOIN dbo.rh_rol  r WITH (NOLOCK) ON rm.id_rol  = r.id_rol
    WHERE (@area IS NULL OR a.uuid = @area)
    ORDER BY a.nombre, r.nombre;
END
GO

-- ---------- RH-05: turnos y rol de guardias ----------
CREATE OR ALTER PROCEDURE dbo.get_turnos
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.nombre, t.hora_inicio, t.hora_fin
    FROM dbo.rh_turno t WITH (NOLOCK)
    ORDER BY t.hora_inicio;
END
GO

CREATE OR ALTER PROCEDURE dbo.get_rol_turnos
    @area         UNIQUEIDENTIFIER = NULL,
    @empleado     UNIQUEIDENTIFIER = NULL,
    @fecha_inicio DATE,
    @fecha_fin    DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT at.uuid, e.uuid AS empleado_uuid, e.nombre AS empleado,
           t.nombre AS turno, t.hora_inicio, t.hora_fin,
           a.nombre AS area, at.fecha, at.es_guardia
    FROM dbo.rh_asignacion_turno at WITH (NOLOCK)
    INNER JOIN dbo.rh_empleado e WITH (NOLOCK) ON at.id_empleado = e.id_empleado
    INNER JOIN dbo.rh_turno    t WITH (NOLOCK) ON at.id_turno    = t.id_turno
    INNER JOIN dbo.rh_area     a WITH (NOLOCK) ON at.id_area     = a.id_area
    WHERE at.fecha BETWEEN @fecha_inicio AND @fecha_fin
      AND (@area     IS NULL OR a.uuid = @area)
      AND (@empleado IS NULL OR e.uuid = @empleado)
    ORDER BY at.fecha, t.hora_inicio, e.nombre;
END
GO

-- ---------- RH-04: asistencia ----------
CREATE OR ALTER PROCEDURE dbo.get_asistencia
    @empleado     UNIQUEIDENTIFIER = NULL,
    @area         UNIQUEIDENTIFIER = NULL,
    @fecha_inicio DATE,
    @fecha_fin    DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.uuid AS empleado_uuid, e.nombre AS empleado, a.nombre AS area,
           s.fecha, s.hora_entrada, s.hora_salida, s.estado,
           CAST(CASE WHEN s.hora_entrada IS NULL OR s.hora_salida IS NULL THEN 0
                     ELSE (DATEDIFF(MINUTE, s.hora_entrada, s.hora_salida) + 1440) % 1440 / 60.0
                END AS DECIMAL(5,2)) AS horas_trabajadas
    FROM dbo.rh_asistencia s WITH (NOLOCK)
    INNER JOIN dbo.rh_empleado e WITH (NOLOCK) ON s.id_empleado = e.id_empleado
    INNER JOIN dbo.rh_area     a WITH (NOLOCK) ON e.id_area     = a.id_area
    WHERE s.fecha BETWEEN @fecha_inicio AND @fecha_fin
      AND (@empleado IS NULL OR e.uuid = @empleado)
      AND (@area     IS NULL OR a.uuid = @area)
    ORDER BY s.fecha, e.nombre;
END
GO

-- ---------- RH-06: incidencias ----------
CREATE OR ALTER PROCEDURE dbo.get_incidencias
    @empleado UNIQUEIDENTIFIER = NULL,
    @estado   VARCHAR(15)      = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT i.uuid, e.uuid AS empleado_uuid, e.nombre AS empleado, i.tipo,
           i.fecha_inicio, i.fecha_fin, i.motivo, i.documento, i.estado
    FROM dbo.rh_incidencia i WITH (NOLOCK)
    INNER JOIN dbo.rh_empleado e WITH (NOLOCK) ON i.id_empleado = e.id_empleado
    WHERE (@empleado IS NULL OR e.uuid   = @empleado)
      AND (@estado   IS NULL OR i.estado = @estado)
    ORDER BY i.fecha_inicio DESC;
END
GO

-- ---------- RH-09: historial de movimientos ----------
CREATE OR ALTER PROCEDURE dbo.get_movimientos
    @empleado UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.uuid AS empleado_uuid, e.nombre AS empleado,
           pa.nombre AS puesto_anterior, pn.nombre AS puesto_nuevo,
           aa.nombre AS area_anterior,   an.nombre AS area_nueva,
           m.fecha_vigencia, m.motivo
    FROM dbo.rh_movimiento_personal m WITH (NOLOCK)
    INNER JOIN dbo.rh_empleado e  WITH (NOLOCK) ON m.id_empleado        = e.id_empleado
    LEFT  JOIN dbo.rh_puesto   pa WITH (NOLOCK) ON m.id_puesto_anterior = pa.id_puesto
    LEFT  JOIN dbo.rh_puesto   pn WITH (NOLOCK) ON m.id_puesto_nuevo    = pn.id_puesto
    LEFT  JOIN dbo.rh_area     aa WITH (NOLOCK) ON m.id_area_anterior   = aa.id_area
    LEFT  JOIN dbo.rh_area     an WITH (NOLOCK) ON m.id_area_nueva      = an.id_area
    WHERE e.uuid = @empleado
    ORDER BY m.fecha_vigencia DESC;
END
GO

-- ---------- CU-45: trabajadores sociales (personal de RH en el área Trabajo Social) ----------
CREATE OR ALTER PROCEDURE dbo.get_trabajadores_sociales
    @fecha DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.uuid, e.nombre, pu.nombre AS puesto, e.contacto, e.estado,
           hoy.turno, CAST(ISNULL(hoy.es_guardia, 0) AS BIT) AS de_guardia
    FROM dbo.rh_empleado e WITH (NOLOCK)
    INNER JOIN dbo.rh_area   a  WITH (NOLOCK) ON e.id_area   = a.id_area
    INNER JOIN dbo.rh_puesto pu WITH (NOLOCK) ON e.id_puesto = pu.id_puesto
    OUTER APPLY (SELECT TOP 1 t.nombre AS turno, at.es_guardia
                 FROM dbo.rh_asignacion_turno at WITH (NOLOCK)
                 INNER JOIN dbo.rh_turno t WITH (NOLOCK) ON at.id_turno = t.id_turno
                 WHERE at.id_empleado = e.id_empleado AND at.fecha = @fecha
                 ORDER BY at.es_guardia DESC) hoy
    WHERE a.nombre = 'Trabajo Social'
    ORDER BY e.estado, e.nombre;
END
GO

-- ---------- CU-37 a CU-40: eventos recibidos (bandeja de avisos) ----------
CREATE OR ALTER PROCEDURE dbo.get_eventos_recibidos
    @tipo      VARCHAR(40) = NULL,
    @procesado BIT         = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ev.uuid, ev.id_paciente, p.nombre AS paciente, ev.tipo, ev.modulo_origen,
           ev.fecha, ev.procesado
    FROM dbo.ts_evento_recibido ev WITH (NOLOCK)
    INNER JOIN dbo.paciente_paciente p WITH (NOLOCK) ON ev.id_paciente = p.id_paciente
    WHERE (@tipo      IS NULL OR ev.tipo      = @tipo)
      AND (@procesado IS NULL OR ev.procesado = @procesado)
    ORDER BY ev.procesado, ev.fecha DESC;
END
GO

-- ---------- CU-41: estatus social del paciente (servicio expuesto) ----------
-- Se agrega es_medico_legal para que la API oculte el detalle (RN-09).
CREATE OR ALTER PROCEDURE dbo.get_estatus_social
    @id_paciente INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        c.uuid                AS caso,
        c.estado              AS estado_caso,
        c.es_medico_legal,
        resp.nombre           AS responsable,
        resp.contacto         AS responsable_contacto,
        niv.nombre            AS nivel_socioeconomico,
        est.estado            AS estado_estudio,
        dh.institucion        AS derechohabiencia_institucion,
        dh.estado             AS derechohabiencia_estado,
        (SELECT COUNT(1) FROM dbo.ts_factor_riesgo fr WITH (NOLOCK)
           INNER JOIN dbo.ts_valoracion v WITH (NOLOCK) ON fr.id_valoracion = v.id_valoracion
           WHERE v.id_caso = c.id_caso) AS banderas_riesgo,
        fam.nombre            AS familiar_responsable
    FROM dbo.ts_caso_social c WITH (NOLOCK)
    LEFT JOIN dbo.rh_empleado resp WITH (NOLOCK) ON c.id_empleado_responsable = resp.id_empleado
    OUTER APPLY (SELECT TOP 1 id_nivel, estado FROM dbo.ts_estudio_socioeconomico WITH (NOLOCK)
                 WHERE id_caso = c.id_caso AND estado IN ('Vigente','Provisional')
                 ORDER BY fecha DESC) est
    LEFT JOIN dbo.ts_nivel_socioeconomico niv WITH (NOLOCK) ON est.id_nivel = niv.id_nivel
    OUTER APPLY (SELECT TOP 1 institucion, estado FROM dbo.paciente_derechohabiencia WITH (NOLOCK)
                 WHERE id_paciente = c.id_paciente ORDER BY fecha_registro DESC) dh
    OUTER APPLY (SELECT TOP 1 nombre FROM dbo.paciente_familiar WITH (NOLOCK)
                 WHERE id_paciente = c.id_paciente AND es_responsable = 1) fam
    WHERE c.id_paciente = @id_paciente AND c.estado = 'Abierto';
END
GO

-- ---------- CU-46: catálogos operativos ----------
CREATE OR ALTER PROCEDURE dbo.get_prioridades
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.nombre, p.descripcion
    FROM dbo.ts_prioridad p WITH (NOLOCK)
    ORDER BY p.id_prioridad;
END
GO

CREATE OR ALTER PROCEDURE dbo.get_niveles_socioeconomicos
AS
BEGIN
    SET NOCOUNT ON;
    SELECT n.nombre, n.descripcion
    FROM dbo.ts_nivel_socioeconomico n WITH (NOLOCK)
    ORDER BY n.id_nivel;
END
GO

PRINT 'SP de lectura de Recursos Humanos e Integración creados.';
GO
