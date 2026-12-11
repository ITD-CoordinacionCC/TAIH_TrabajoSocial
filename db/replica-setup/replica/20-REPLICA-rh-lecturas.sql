-- 20-REPLICA-rh-lecturas.sql  ·  CORRER EN LA REPLICA (1434)
-- SPs de lectura de RRHH (firmas correctas: @area/@estado). Solo tablas rh_*.
-- Idempotente (CREATE OR ALTER). Reemplaza versiones viejas desplegadas.
SET NOCOUNT ON;
GO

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

PRINT 'RRHH lecturas desplegadas en la replica.';
GO
