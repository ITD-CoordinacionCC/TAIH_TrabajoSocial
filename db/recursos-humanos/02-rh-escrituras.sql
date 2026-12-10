-- ====================================================================
--  02-rh-escrituras.sql  ·  Persona 3: Recursos Humanos + Integración
--  CORRER SOLO EN LA PRIMARIA (después de init.sql). Las escrituras
--  llegan a la réplica por la replicación transaccional de las tablas.
--  Convenciones: idempotente (CREATE OR ALTER), TRY/CATCH con
--  transacción cuando hay más de una escritura, y respuesta
--  SELECT 'codigo','mensaje' (estilo HTTP) igual que el resto del módulo.
-- ====================================================================
USE TAIH_TrabajoSocial;
GO

-- ---------- RH-03: áreas / servicios y organigrama ----------
CREATE OR ALTER PROCEDURE dbo.post_area
    @nombre     VARCHAR(120),
    @tipo       VARCHAR(60)      = NULL,
    @area_padre UNIQUEIDENTIFIER = NULL,
    @jefe       UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.rh_area WHERE nombre = @nombre)
    BEGIN SELECT '409' AS codigo, 'Ya existe un área con ese nombre' AS mensaje; RETURN; END
    DECLARE @idPadre INT = (SELECT id_area     FROM dbo.rh_area     WHERE uuid = @area_padre);
    DECLARE @idJefe  INT = (SELECT id_empleado FROM dbo.rh_empleado WHERE uuid = @jefe AND estado = 'Activo');
    IF @area_padre IS NOT NULL AND @idPadre IS NULL
    BEGIN SELECT '404' AS codigo, 'Área padre no encontrada' AS mensaje; RETURN; END
    IF @jefe IS NOT NULL AND @idJefe IS NULL
    BEGIN SELECT '404' AS codigo, 'Jefe no encontrado o inactivo' AS mensaje; RETURN; END
    INSERT INTO dbo.rh_area (nombre, tipo, id_area_padre, id_jefe_empleado)
    VALUES (@nombre, @tipo, @idPadre, @idJefe);
    SELECT '201' AS codigo, 'Área registrada' AS mensaje;
END
GO

CREATE OR ALTER PROCEDURE dbo.patch_area
    @uuid       UNIQUEIDENTIFIER,
    @nombre     VARCHAR(120)     = NULL,
    @tipo       VARCHAR(60)      = NULL,
    @area_padre UNIQUEIDENTIFIER = NULL,
    @jefe       UNIQUEIDENTIFIER = NULL,
    @activa     BIT              = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.rh_area WHERE uuid = @uuid)
    BEGIN SELECT '404' AS codigo, 'Área no encontrada' AS mensaje; RETURN; END
    IF @area_padre = @uuid
    BEGIN SELECT '400' AS codigo, 'Un área no puede ser su propia área padre' AS mensaje; RETURN; END
    DECLARE @idPadre INT = (SELECT id_area     FROM dbo.rh_area     WHERE uuid = @area_padre);
    DECLARE @idJefe  INT = (SELECT id_empleado FROM dbo.rh_empleado WHERE uuid = @jefe AND estado = 'Activo');
    IF @area_padre IS NOT NULL AND @idPadre IS NULL
    BEGIN SELECT '404' AS codigo, 'Área padre no encontrada' AS mensaje; RETURN; END
    IF @jefe IS NOT NULL AND @idJefe IS NULL
    BEGIN SELECT '404' AS codigo, 'Jefe no encontrado o inactivo' AS mensaje; RETURN; END
    -- RH-03 1a: las áreas no se eliminan; solo se inactivan.
    UPDATE dbo.rh_area
    SET nombre           = COALESCE(@nombre, nombre),
        tipo             = COALESCE(@tipo, tipo),
        id_area_padre    = COALESCE(@idPadre, id_area_padre),
        id_jefe_empleado = COALESCE(@idJefe, id_jefe_empleado),
        activa           = COALESCE(@activa, activa)
    WHERE uuid = @uuid;
    SELECT '200' AS codigo, 'Área actualizada' AS mensaje;
END
GO

-- ---------- RH-02: puestos y plazas ----------
CREATE OR ALTER PROCEDURE dbo.post_puesto
    @nombre      VARCHAR(120),
    @rol         VARCHAR(80),
    @descripcion VARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idRol INT = (SELECT id_rol FROM dbo.rh_rol WHERE nombre = @rol);
    IF @idRol IS NULL
    BEGIN SELECT '400' AS codigo, 'Rol no válido' AS mensaje; RETURN; END
    IF EXISTS (SELECT 1 FROM dbo.rh_puesto WHERE nombre = @nombre)
    BEGIN SELECT '409' AS codigo, 'Ya existe un puesto con ese nombre' AS mensaje; RETURN; END
    INSERT INTO dbo.rh_puesto (nombre, id_rol, descripcion) VALUES (@nombre, @idRol, @descripcion);
    SELECT '201' AS codigo, 'Puesto registrado' AS mensaje;
END
GO

CREATE OR ALTER PROCEDURE dbo.patch_puesto
    @uuid        UNIQUEIDENTIFIER,
    @nombre      VARCHAR(120) = NULL,
    @rol         VARCHAR(80)  = NULL,
    @descripcion VARCHAR(250) = NULL,
    @activo      BIT          = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.rh_puesto WHERE uuid = @uuid)
    BEGIN SELECT '404' AS codigo, 'Puesto no encontrado' AS mensaje; RETURN; END
    DECLARE @idRol INT = (SELECT id_rol FROM dbo.rh_rol WHERE nombre = @rol);
    IF @rol IS NOT NULL AND @idRol IS NULL
    BEGIN SELECT '400' AS codigo, 'Rol no válido' AS mensaje; RETURN; END
    -- RH-02 1a: un puesto en uso no se elimina; solo se inactiva.
    UPDATE dbo.rh_puesto
    SET nombre      = COALESCE(@nombre, nombre),
        id_rol      = COALESCE(@idRol, id_rol),
        descripcion = COALESCE(@descripcion, descripcion),
        activo      = COALESCE(@activo, activo)
    WHERE uuid = @uuid;
    SELECT '200' AS codigo, 'Puesto actualizado' AS mensaje;
END
GO

CREATE OR ALTER PROCEDURE dbo.post_plazas
    @puesto   UNIQUEIDENTIFIER,
    @area     UNIQUEIDENTIFIER,
    @cantidad INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idPuesto INT = (SELECT id_puesto FROM dbo.rh_puesto WHERE uuid = @puesto AND activo = 1);
    DECLARE @idArea   INT = (SELECT id_area   FROM dbo.rh_area   WHERE uuid = @area   AND activa = 1);
    IF @idPuesto IS NULL OR @idArea IS NULL
    BEGIN SELECT '404' AS codigo, 'Puesto o área no encontrados o inactivos' AS mensaje; RETURN; END
    IF @cantidad < 1
    BEGIN SELECT '400' AS codigo, 'La cantidad de plazas debe ser mayor a cero' AS mensaje; RETURN; END
    INSERT INTO dbo.rh_plaza (id_puesto, id_area)
    SELECT TOP (@cantidad) @idPuesto, @idArea
    FROM sys.all_objects;
    SELECT '201' AS codigo, 'Plazas registradas' AS mensaje;
END
GO

-- ---------- Roles y roles por módulo ----------
CREATE OR ALTER PROCEDURE dbo.post_rol
    @nombre      VARCHAR(80),
    @descripcion VARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.rh_rol WHERE nombre = @nombre)
    BEGIN SELECT '409' AS codigo, 'El rol ya existe' AS mensaje; RETURN; END
    INSERT INTO dbo.rh_rol (nombre, descripcion) VALUES (@nombre, @descripcion);
    SELECT '201' AS codigo, 'Rol registrado' AS mensaje;
END
GO

CREATE OR ALTER PROCEDURE dbo.post_rol_modulo
    @area UNIQUEIDENTIFIER,
    @rol  VARCHAR(80)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idArea INT = (SELECT id_area FROM dbo.rh_area WHERE uuid = @area);
    DECLARE @idRol  INT = (SELECT id_rol  FROM dbo.rh_rol  WHERE nombre = @rol);
    IF @idArea IS NULL OR @idRol IS NULL
    BEGIN SELECT '404' AS codigo, 'Área o rol no encontrados' AS mensaje; RETURN; END
    IF EXISTS (SELECT 1 FROM dbo.rh_rol_por_modulo WHERE id_area = @idArea AND id_rol = @idRol)
    BEGIN SELECT '409' AS codigo, 'El módulo ya tiene ese rol' AS mensaje; RETURN; END
    INSERT INTO dbo.rh_rol_por_modulo (id_area, id_rol) VALUES (@idArea, @idRol);
    SELECT '201' AS codigo, 'Rol asignado al módulo' AS mensaje;
END
GO

-- ---------- RH-07: alta de personal (contratación) ----------
-- Reemplaza la versión de init.sql: ahora recibe uuid de puesto y área y
-- ocupa una plaza libre (RH-07 2a: sin plaza no hay alta).
CREATE OR ALTER PROCEDURE dbo.post_empleado
    @nombre        VARCHAR(200),
    @curp          VARCHAR(18)      = NULL,
    @contacto      VARCHAR(150)     = NULL,
    @puesto        UNIQUEIDENTIFIER,
    @area          UNIQUEIDENTIFIER,
    @tipo_contrato VARCHAR(50)      = NULL,
    @fecha_ingreso DATE,
    @especialidad       VARCHAR(100) = NULL,
    @cedula_profesional VARCHAR(30)  = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idPuesto INT = (SELECT id_puesto FROM dbo.rh_puesto WHERE uuid = @puesto AND activo = 1);
    DECLARE @idArea   INT = (SELECT id_area   FROM dbo.rh_area   WHERE uuid = @area   AND activa = 1);
    IF @idPuesto IS NULL OR @idArea IS NULL
    BEGIN SELECT '404' AS codigo, 'Puesto o área no encontrados o inactivos' AS mensaje; RETURN; END
    IF @curp IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.rh_empleado WHERE curp = @curp)
    BEGIN SELECT '409' AS codigo, 'Ya existe un empleado con esa CURP; edita su expediente' AS mensaje; RETURN; END
    DECLARE @idPlaza INT = (SELECT TOP 1 id_plaza FROM dbo.rh_plaza
                            WHERE id_puesto = @idPuesto AND id_area = @idArea AND ocupada = 0
                            ORDER BY id_plaza);
    IF @idPlaza IS NULL
    BEGIN SELECT '409' AS codigo, 'No hay plaza disponible para ese puesto en el área' AS mensaje; RETURN; END
    BEGIN TRY
        BEGIN TRAN;
        INSERT INTO dbo.rh_empleado (nombre, curp, contacto, id_puesto, id_area, tipo_contrato, fecha_ingreso, especialidad, cedula_profesional)
        VALUES (@nombre, @curp, @contacto, @idPuesto, @idArea, @tipo_contrato, @fecha_ingreso, @especialidad, @cedula_profesional);
        UPDATE dbo.rh_plaza SET ocupada = 1 WHERE id_plaza = @idPlaza;
        COMMIT;
        SELECT '201' AS codigo, 'Empleado dado de alta' AS mensaje;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        SELECT '500' AS codigo, ERROR_MESSAGE() AS mensaje;
    END CATCH
END
GO

-- ---------- RH-01: editar el expediente del empleado ----------
-- Reemplaza la versión de init.sql: el cambio de puesto o área ya no se
-- hace aquí sino con post_movimiento (RH-09), para conservar el historial.
CREATE OR ALTER PROCEDURE dbo.patch_empleado
    @uuid          UNIQUEIDENTIFIER,
    @nombre        VARCHAR(200) = NULL,
    @curp          VARCHAR(18)  = NULL,
    @contacto      VARCHAR(150) = NULL,
    @tipo_contrato VARCHAR(50)  = NULL,
    @especialidad       VARCHAR(100) = NULL,
    @cedula_profesional VARCHAR(30)  = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.rh_empleado WHERE uuid = @uuid)
    BEGIN SELECT '404' AS codigo, 'Empleado no encontrado' AS mensaje; RETURN; END
    IF @curp IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.rh_empleado WHERE curp = @curp AND uuid <> @uuid)
    BEGIN SELECT '409' AS codigo, 'Otro empleado ya tiene esa CURP' AS mensaje; RETURN; END
    UPDATE dbo.rh_empleado
    SET nombre        = COALESCE(@nombre, nombre),
        curp          = COALESCE(@curp, curp),
        contacto      = COALESCE(@contacto, contacto),
        tipo_contrato = COALESCE(@tipo_contrato, tipo_contrato),
        especialidad       = COALESCE(@especialidad, especialidad),
        cedula_profesional = COALESCE(@cedula_profesional, cedula_profesional)
    WHERE uuid = @uuid;
    SELECT '200' AS codigo, 'Expediente actualizado' AS mensaje;
END
GO

-- ---------- RH-08: baja de personal ----------
-- Reemplaza la versión de init.sql: libera la plaza y avisa si el
-- empleado tiene guardias o turnos futuros (RH-08 1a). Con @forzar = 1
-- se da de baja de todos modos y se quitan esas asignaciones.
CREATE OR ALTER PROCEDURE dbo.post_baja_empleado
    @uuid       UNIQUEIDENTIFIER,
    @motivo     VARCHAR(250) = NULL,
    @fecha_baja DATE         = NULL,
    @forzar     BIT          = 0
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idEmp INT, @idPuesto INT, @idArea INT;
    SELECT @idEmp = id_empleado, @idPuesto = id_puesto, @idArea = id_area
    FROM dbo.rh_empleado WHERE uuid = @uuid AND estado = 'Activo';
    IF @idEmp IS NULL
    BEGIN SELECT '404' AS codigo, 'Empleado no encontrado o ya inactivo' AS mensaje; RETURN; END
    DECLARE @fecha DATE = COALESCE(@fecha_baja, CAST(SYSUTCDATETIME() AS DATE));
    IF @forzar = 0 AND EXISTS (SELECT 1 FROM dbo.rh_asignacion_turno WHERE id_empleado = @idEmp AND fecha > @fecha)
    BEGIN SELECT '409' AS codigo, 'El empleado tiene turnos o guardias pendientes; reasígnalos o confirma la baja' AS mensaje; RETURN; END
    BEGIN TRY
        BEGIN TRAN;
        DELETE FROM dbo.rh_asignacion_turno WHERE id_empleado = @idEmp AND fecha > @fecha;
        UPDATE dbo.rh_empleado SET estado = 'Inactivo', fecha_baja = @fecha WHERE id_empleado = @idEmp;
        UPDATE TOP (1) dbo.rh_plaza SET ocupada = 0
        WHERE id_puesto = @idPuesto AND id_area = @idArea AND ocupada = 1;
        INSERT INTO dbo.rh_movimiento_personal (id_empleado, id_puesto_anterior, id_area_anterior, fecha_vigencia, motivo)
        VALUES (@idEmp, @idPuesto, @idArea, @fecha, CONCAT('Baja: ', COALESCE(@motivo, 'sin motivo')));
        COMMIT;
        SELECT '200' AS codigo, 'Empleado dado de baja' AS mensaje;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        SELECT '500' AS codigo, ERROR_MESSAGE() AS mensaje;
    END CATCH
END
GO

-- ---------- RH-09: movimientos (cambio de puesto o área) ----------
CREATE OR ALTER PROCEDURE dbo.post_movimiento
    @empleado       UNIQUEIDENTIFIER,
    @puesto         UNIQUEIDENTIFIER = NULL,
    @area           UNIQUEIDENTIFIER = NULL,
    @fecha_vigencia DATE,
    @motivo         VARCHAR(250)     = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idEmp INT, @puestoAnt INT, @areaAnt INT;
    SELECT @idEmp = id_empleado, @puestoAnt = id_puesto, @areaAnt = id_area
    FROM dbo.rh_empleado WHERE uuid = @empleado AND estado = 'Activo';
    IF @idEmp IS NULL
    BEGIN SELECT '404' AS codigo, 'Empleado no encontrado o inactivo' AS mensaje; RETURN; END
    DECLARE @puestoNue INT = COALESCE((SELECT id_puesto FROM dbo.rh_puesto WHERE uuid = @puesto AND activo = 1), @puestoAnt);
    DECLARE @areaNue   INT = COALESCE((SELECT id_area   FROM dbo.rh_area   WHERE uuid = @area   AND activa = 1), @areaAnt);
    IF @puestoNue = @puestoAnt AND @areaNue = @areaAnt
    BEGIN SELECT '400' AS codigo, 'El movimiento no cambia el puesto ni el área (o no existen)' AS mensaje; RETURN; END
    DECLARE @idPlaza INT = (SELECT TOP 1 id_plaza FROM dbo.rh_plaza
                            WHERE id_puesto = @puestoNue AND id_area = @areaNue AND ocupada = 0
                            ORDER BY id_plaza);
    IF @idPlaza IS NULL
    BEGIN SELECT '409' AS codigo, 'No hay plaza disponible para el nuevo puesto o área' AS mensaje; RETURN; END
    BEGIN TRY
        BEGIN TRAN;
        UPDATE TOP (1) dbo.rh_plaza SET ocupada = 0
        WHERE id_puesto = @puestoAnt AND id_area = @areaAnt AND ocupada = 1;
        UPDATE dbo.rh_plaza SET ocupada = 1 WHERE id_plaza = @idPlaza;
        UPDATE dbo.rh_empleado SET id_puesto = @puestoNue, id_area = @areaNue WHERE id_empleado = @idEmp;
        INSERT INTO dbo.rh_movimiento_personal
            (id_empleado, id_puesto_anterior, id_puesto_nuevo, id_area_anterior, id_area_nueva, fecha_vigencia, motivo)
        VALUES (@idEmp, @puestoAnt, @puestoNue, @areaAnt, @areaNue, @fecha_vigencia, @motivo);
        COMMIT;
        SELECT '201' AS codigo, 'Movimiento registrado' AS mensaje;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        SELECT '500' AS codigo, ERROR_MESSAGE() AS mensaje;
    END CATCH
END
GO

-- ---------- RH-05: asignar turno o guardia ----------
CREATE OR ALTER PROCEDURE dbo.post_asignacion_turno
    @empleado   UNIQUEIDENTIFIER,
    @turno      VARCHAR(40),
    @area       UNIQUEIDENTIFIER,
    @fecha      DATE,
    @es_guardia BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idEmp   INT = (SELECT id_empleado FROM dbo.rh_empleado WHERE uuid = @empleado AND estado = 'Activo');
    DECLARE @idTurno INT = (SELECT id_turno    FROM dbo.rh_turno    WHERE nombre = @turno);
    DECLARE @idArea  INT = (SELECT id_area     FROM dbo.rh_area     WHERE uuid = @area AND activa = 1);
    IF @idEmp IS NULL OR @idTurno IS NULL OR @idArea IS NULL
    BEGIN SELECT '404' AS codigo, 'Empleado, turno o área no encontrados' AS mensaje; RETURN; END
    -- RH-05 2a: el empleado no puede quedar duplicado en el mismo turno del mismo día.
    IF EXISTS (SELECT 1 FROM dbo.rh_asignacion_turno WHERE id_empleado = @idEmp AND fecha = @fecha AND id_turno = @idTurno)
    BEGIN SELECT '409' AS codigo, 'El empleado ya tiene asignado ese turno ese día' AS mensaje; RETURN; END
    IF EXISTS (SELECT 1 FROM dbo.rh_incidencia WHERE id_empleado = @idEmp AND estado = 'Autorizada'
               AND @fecha BETWEEN fecha_inicio AND fecha_fin)
    BEGIN SELECT '409' AS codigo, 'El empleado tiene una incidencia autorizada ese día' AS mensaje; RETURN; END
    INSERT INTO dbo.rh_asignacion_turno (id_empleado, id_turno, id_area, fecha, es_guardia)
    VALUES (@idEmp, @idTurno, @idArea, @fecha, @es_guardia);
    SELECT '201' AS codigo, 'Turno asignado' AS mensaje;
END
GO

-- ---------- RH-04: registrar entrada o salida ----------
-- Entrada: si llega después de la hora del turno + tolerancia, queda como Retardo.
CREATE OR ALTER PROCEDURE dbo.post_asistencia
    @empleado   UNIQUEIDENTIFIER,
    @fecha      DATE,
    @hora       TIME,
    @tipo       VARCHAR(10),          -- 'Entrada' | 'Salida'
    @tolerancia INT = 10              -- minutos
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idEmp INT = (SELECT id_empleado FROM dbo.rh_empleado WHERE uuid = @empleado AND estado = 'Activo');
    IF @idEmp IS NULL
    BEGIN SELECT '404' AS codigo, 'Empleado no encontrado o inactivo' AS mensaje; RETURN; END
    IF @tipo NOT IN ('Entrada','Salida')
    BEGIN SELECT '400' AS codigo, 'Tipo de registro no válido' AS mensaje; RETURN; END
    DECLARE @idAsis INT = (SELECT id_asistencia FROM dbo.rh_asistencia WHERE id_empleado = @idEmp AND fecha = @fecha);
    IF @tipo = 'Entrada'
    BEGIN
        IF @idAsis IS NOT NULL
        BEGIN SELECT '409' AS codigo, 'La entrada de ese día ya está registrada' AS mensaje; RETURN; END
        DECLARE @inicio TIME = (SELECT TOP 1 t.hora_inicio FROM dbo.rh_asignacion_turno at
                                INNER JOIN dbo.rh_turno t ON at.id_turno = t.id_turno
                                WHERE at.id_empleado = @idEmp AND at.fecha = @fecha
                                ORDER BY t.hora_inicio);
        DECLARE @estado VARCHAR(10) = CASE WHEN @inicio IS NOT NULL
                                            AND DATEDIFF(MINUTE, @inicio, @hora) > @tolerancia
                                           THEN 'Retardo' ELSE 'Normal' END;
        INSERT INTO dbo.rh_asistencia (id_empleado, fecha, hora_entrada, estado)
        VALUES (@idEmp, @fecha, @hora, @estado);
        SELECT '201' AS codigo, CONCAT('Entrada registrada (', @estado, ')') AS mensaje;
        RETURN;
    END
    IF @idAsis IS NULL
    BEGIN SELECT '409' AS codigo, 'No hay entrada registrada ese día' AS mensaje; RETURN; END
    UPDATE dbo.rh_asistencia SET hora_salida = @hora WHERE id_asistencia = @idAsis;
    SELECT '200' AS codigo, 'Salida registrada' AS mensaje;
END
GO

-- ---------- RH-06: incidencias ----------
-- Reemplaza la versión de init.sql: valida fechas y decide el estado:
-- permisos y vacaciones quedan PorAutorizar; faltas e incapacidades, Autorizada.
CREATE OR ALTER PROCEDURE dbo.post_incidencia
    @empleado     UNIQUEIDENTIFIER,
    @tipo         VARCHAR(20),
    @fecha_inicio DATE,
    @fecha_fin    DATE,
    @motivo       VARCHAR(250) = NULL,
    @documento    VARCHAR(250) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @idEmp INT = (SELECT id_empleado FROM dbo.rh_empleado WHERE uuid = @empleado AND estado = 'Activo');
    IF @idEmp IS NULL
    BEGIN SELECT '404' AS codigo, 'Empleado no encontrado o inactivo' AS mensaje; RETURN; END
    IF @tipo NOT IN ('Falta','Permiso','Vacaciones','Incapacidad')
    BEGIN SELECT '400' AS codigo, 'Tipo de incidencia no válido' AS mensaje; RETURN; END
    IF @fecha_fin < @fecha_inicio
    BEGIN SELECT '400' AS codigo, 'La fecha final no puede ser anterior a la inicial' AS mensaje; RETURN; END
    IF EXISTS (SELECT 1 FROM dbo.rh_incidencia WHERE id_empleado = @idEmp AND estado <> 'Rechazada'
               AND fecha_inicio <= @fecha_fin AND fecha_fin >= @fecha_inicio)
    BEGIN SELECT '409' AS codigo, 'Ya hay una incidencia en esas fechas' AS mensaje; RETURN; END
    DECLARE @estado VARCHAR(15) = CASE WHEN @tipo IN ('Permiso','Vacaciones') THEN 'PorAutorizar' ELSE 'Autorizada' END;
    INSERT INTO dbo.rh_incidencia (id_empleado, tipo, fecha_inicio, fecha_fin, motivo, documento, estado)
    VALUES (@idEmp, @tipo, @fecha_inicio, @fecha_fin, @motivo, @documento, @estado);
    SELECT '201' AS codigo, CONCAT('Incidencia registrada (', @estado, ')') AS mensaje;
END
GO

CREATE OR ALTER PROCEDURE dbo.patch_incidencia
    @uuid   UNIQUEIDENTIFIER,
    @estado VARCHAR(15)               -- 'Autorizada' | 'Rechazada'
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @actual VARCHAR(15) = (SELECT estado FROM dbo.rh_incidencia WHERE uuid = @uuid);
    IF @actual IS NULL
    BEGIN SELECT '404' AS codigo, 'Incidencia no encontrada' AS mensaje; RETURN; END
    IF @estado NOT IN ('Autorizada','Rechazada')
    BEGIN SELECT '400' AS codigo, 'Estado no válido' AS mensaje; RETURN; END
    IF @actual <> 'PorAutorizar'
    BEGIN SELECT '409' AS codigo, 'La incidencia ya fue resuelta' AS mensaje; RETURN; END
    UPDATE dbo.rh_incidencia SET estado = @estado WHERE uuid = @uuid;
    SELECT '200' AS codigo, 'Incidencia actualizada' AS mensaje;
END
GO

-- ---------- CU-37 a CU-40: recibir avisos de otros módulos ----------
-- CU-38 2a: si llega una defunción y el paciente no tiene caso abierto,
-- se abre uno con origen 'Defuncion' para que Trabajo Social atienda a la familia.
CREATE OR ALTER PROCEDURE dbo.post_evento_recibido
    @id_paciente   INT,
    @tipo          VARCHAR(40),
    @modulo_origen VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.paciente_paciente WHERE id_paciente = @id_paciente)
    BEGIN SELECT '404' AS codigo, 'Paciente no encontrado' AS mensaje; RETURN; END
    IF @tipo NOT IN ('altaProgramada','defuncion','altaVoluntaria','abandono','inasistencia')
    BEGIN SELECT '400' AS codigo, 'Tipo de aviso no válido' AS mensaje; RETURN; END
    BEGIN TRY
        BEGIN TRAN;
        INSERT INTO dbo.ts_evento_recibido (id_paciente, tipo, modulo_origen)
        VALUES (@id_paciente, @tipo, @modulo_origen);
        IF @tipo = 'defuncion' AND NOT EXISTS (SELECT 1 FROM dbo.ts_caso_social
                                               WHERE id_paciente = @id_paciente AND estado = 'Abierto')
            INSERT INTO dbo.ts_caso_social (id_paciente, episodio, origen)
            VALUES (@id_paciente, 'Defuncion', 'Defuncion');
        COMMIT;
        SELECT '201' AS codigo, 'Aviso recibido' AS mensaje;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        SELECT '500' AS codigo, ERROR_MESSAGE() AS mensaje;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.patch_evento_recibido
    @uuid UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.ts_evento_recibido WHERE uuid = @uuid)
    BEGIN SELECT '404' AS codigo, 'Aviso no encontrado' AS mensaje; RETURN; END
    UPDATE dbo.ts_evento_recibido SET procesado = 1 WHERE uuid = @uuid;
    SELECT '200' AS codigo, 'Aviso marcado como atendido' AS mensaje;
END
GO

-- ---------- CU-46: catálogos operativos ----------
CREATE OR ALTER PROCEDURE dbo.post_prioridad
    @nombre      VARCHAR(20),
    @descripcion VARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.ts_prioridad WHERE nombre = @nombre)
    BEGIN SELECT '409' AS codigo, 'La prioridad ya existe' AS mensaje; RETURN; END
    INSERT INTO dbo.ts_prioridad (nombre, descripcion) VALUES (@nombre, @descripcion);
    SELECT '201' AS codigo, 'Prioridad registrada' AS mensaje;
END
GO

CREATE OR ALTER PROCEDURE dbo.patch_prioridad
    @nombre      VARCHAR(20),
    @descripcion VARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.ts_prioridad WHERE nombre = @nombre)
    BEGIN SELECT '404' AS codigo, 'Prioridad no encontrada' AS mensaje; RETURN; END
    UPDATE dbo.ts_prioridad SET descripcion = @descripcion WHERE nombre = @nombre;
    SELECT '200' AS codigo, 'Prioridad actualizada' AS mensaje;
END
GO

CREATE OR ALTER PROCEDURE dbo.post_nivel_socioeconomico
    @nombre      VARCHAR(40),
    @descripcion VARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.ts_nivel_socioeconomico WHERE nombre = @nombre)
    BEGIN SELECT '409' AS codigo, 'El nivel ya existe' AS mensaje; RETURN; END
    INSERT INTO dbo.ts_nivel_socioeconomico (nombre, descripcion) VALUES (@nombre, @descripcion);
    SELECT '201' AS codigo, 'Nivel registrado' AS mensaje;
END
GO

CREATE OR ALTER PROCEDURE dbo.patch_nivel_socioeconomico
    @nombre      VARCHAR(40),
    @descripcion VARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.ts_nivel_socioeconomico WHERE nombre = @nombre)
    BEGIN SELECT '404' AS codigo, 'Nivel no encontrado' AS mensaje; RETURN; END
    UPDATE dbo.ts_nivel_socioeconomico SET descripcion = @descripcion WHERE nombre = @nombre;
    SELECT '200' AS codigo, 'Nivel actualizado' AS mensaje;
END
GO

PRINT 'SP de escritura de Recursos Humanos e Integración creados.';
GO
