-- CU-13
CREATE OR ALTER PROCEDURE dbo.post_ts_registrar_orientacion
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @caso uniqueidentifier,
    @dirigido_a varchar(50),
    @tema varchar(120),
    @contenido varchar(1000),
    @material_entregado varchar(200)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '201', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @caso AS caso, @dirigido_a AS dirigido_a, @tema AS tema, @contenido AS contenido, @material_entregado AS material_entregado
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE uuid = @caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF @estado_caso <> 'Abierto'
            THROW 50409, N'El caso está cerrado', 1;
        IF NULLIF(LTRIM(RTRIM(@dirigido_a)), '') IS NULL
            THROW 50400, N'dirigido_a es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@tema)), '') IS NULL
            THROW 50400, N'tema es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@contenido)), '') IS NULL
            THROW 50400, N'contenido es obligatorio', 1;
        INSERT dbo.ts_orientacion (uuid, id_caso, dirigido_a, tema, contenido, material_entregado, id_empleado)
        VALUES (@uuid, @id_caso, @dirigido_a, @tema, @contenido, @material_entregado, @id_actor);
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-15
CREATE OR ALTER PROCEDURE dbo.post_ts_registrar_gestion_donadores
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @caso uniqueidentifier,
    @cirugia_ref varchar(60),
    @donadores_requeridos int,
    @fecha_limite date
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '201', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @caso AS caso, @cirugia_ref AS cirugia_ref, @donadores_requeridos AS donadores_requeridos, @fecha_limite AS fecha_limite
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE uuid = @caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF @estado_caso <> 'Abierto'
            THROW 50409, N'El caso está cerrado', 1;
        IF NULLIF(LTRIM(RTRIM(@cirugia_ref)), '') IS NULL
            THROW 50400, N'cirugia_ref es obligatorio', 1;
        IF @donadores_requeridos IS NULL
            THROW 50400, N'donadores_requeridos es obligatorio', 1;
        IF @fecha_limite IS NULL
            THROW 50400, N'fecha_limite es obligatorio', 1;
        IF @donadores_requeridos <= 0
            THROW 50400, N'El número de donadores debe ser positivo', 1;
        IF EXISTS (SELECT 1 FROM dbo.ts_gestion_donadores WITH (UPDLOCK, HOLDLOCK) WHERE id_caso = @id_caso AND cirugia_ref = @cirugia_ref)
            THROW 50409, N'Ya existe gestión para la cirugía', 1;
        INSERT dbo.ts_gestion_donadores (uuid, id_caso, cirugia_ref, donadores_requeridos, fecha_limite, estado)
        VALUES (@uuid, @id_caso, @cirugia_ref, @donadores_requeridos, @fecha_limite, 'EnGestion');
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-15
CREATE OR ALTER PROCEDURE dbo.patch_ts_actualizar_gestion_donadores
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @fecha_limite date
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '200', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @fecha_limite AS fecha_limite
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso FROM dbo.ts_gestion_donadores WHERE uuid = @uuid;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE id_caso = @id_caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.ts_gestion_donadores WITH (UPDLOCK, HOLDLOCK) WHERE uuid = @uuid)
            THROW 50404, N'Registro no encontrado', 1;
        IF @fecha_limite IS NULL
            THROW 50400, N'fecha_limite es obligatorio', 1;
        UPDATE dbo.ts_gestion_donadores
        SET fecha_limite = @fecha_limite
        WHERE uuid = @uuid;
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-15
CREATE OR ALTER PROCEDURE dbo.post_ts_registrar_resultado_donador
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @gestion uniqueidentifier,
    @referencia varchar(100),
    @resultado varchar(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '201', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @gestion AS gestion, @referencia AS referencia, @resultado AS resultado
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        DECLARE @id_gestion int;
        SELECT @id_gestion = id_gestion_donadores, @id_caso = id_caso
        FROM dbo.ts_gestion_donadores WITH (UPDLOCK, HOLDLOCK) WHERE uuid = @gestion;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE id_caso = @id_caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF @estado_caso <> 'Abierto'
            THROW 50409, N'El caso está cerrado', 1;
        IF NULLIF(LTRIM(RTRIM(@referencia)), '') IS NULL
            THROW 50400, N'referencia es obligatorio', 1;
        IF @resultado IS NULL
            THROW 50400, N'resultado es obligatorio', 1;
        IF @resultado NOT IN (N'Apto', N'NoApto')
            THROW 50400, N'resultado inválido', 1;
        IF EXISTS (SELECT 1 FROM dbo.ts_resultado_donador WHERE id_gestion_donadores = @id_gestion AND referencia = @referencia)
            THROW 50409, N'Resultado ya registrado', 1;
        INSERT dbo.ts_resultado_donador (uuid, referencia, resultado, id_gestion_donadores)
        VALUES (@uuid, @referencia, @resultado, @id_gestion);
        UPDATE d SET estado = CASE WHEN d.donadores_requeridos <= (
            SELECT COUNT(*) FROM dbo.ts_resultado_donador r
            WHERE r.id_gestion_donadores = @id_gestion AND r.resultado = 'Apto'
        ) THEN 'Cumplido' ELSE 'EnGestion' END
        FROM dbo.ts_gestion_donadores d WHERE id_gestion_donadores = @id_gestion;
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-16
CREATE OR ALTER PROCEDURE dbo.post_ts_registrar_tramite
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @caso uniqueidentifier,
    @tipo varchar(120),
    @area_responsable varchar(120),
    @fecha_compromiso date
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '201', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @caso AS caso, @tipo AS tipo, @area_responsable AS area_responsable, @fecha_compromiso AS fecha_compromiso
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE uuid = @caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF @estado_caso <> 'Abierto'
            THROW 50409, N'El caso está cerrado', 1;
        IF NULLIF(LTRIM(RTRIM(@tipo)), '') IS NULL
            THROW 50400, N'tipo es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@area_responsable)), '') IS NULL
            THROW 50400, N'area_responsable es obligatorio', 1;
        IF @fecha_compromiso IS NULL
            THROW 50400, N'fecha_compromiso es obligatorio', 1;
        INSERT dbo.ts_tramite (uuid, id_caso, tipo, area_responsable, fecha_compromiso)
        VALUES (@uuid, @id_caso, @tipo, @area_responsable, @fecha_compromiso);
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-16
CREATE OR ALTER PROCEDURE dbo.patch_ts_actualizar_tramite
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @estado varchar(12),
    @avance varchar(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '200', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @estado AS estado, @avance AS avance
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso FROM dbo.ts_tramite WHERE uuid = @uuid;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE id_caso = @id_caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.ts_tramite WITH (UPDLOCK, HOLDLOCK) WHERE uuid = @uuid)
            THROW 50404, N'Registro no encontrado', 1;
        IF @estado IS NULL
            THROW 50400, N'estado es obligatorio', 1;
        IF @estado NOT IN (N'EnGestion', N'Concluido', N'Rechazado')
            THROW 50400, N'estado inválido', 1;
        IF NULLIF(LTRIM(RTRIM(@avance)), '') IS NULL
            THROW 50400, N'avance es obligatorio', 1;
        IF EXISTS (SELECT 1 FROM dbo.ts_tramite WHERE uuid = @uuid AND estado <> 'EnGestion')
            THROW 50409, N'El trámite ya concluyó', 1;
        UPDATE dbo.ts_tramite
        SET estado = @estado,
            avance = @avance
        WHERE uuid = @uuid;
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-17
CREATE OR ALTER PROCEDURE dbo.post_ts_registrar_derivacion
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @caso uniqueidentifier,
    @modulo_destino varchar(80),
    @motivo varchar(500),
    @prioridad varchar(20),
    @destino_integrado bit
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '201', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @caso AS caso, @modulo_destino AS modulo_destino, @motivo AS motivo, @prioridad AS prioridad, @destino_integrado AS destino_integrado
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE uuid = @caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF @estado_caso <> 'Abierto'
            THROW 50409, N'El caso está cerrado', 1;
        IF NULLIF(LTRIM(RTRIM(@modulo_destino)), '') IS NULL
            THROW 50400, N'modulo_destino es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@motivo)), '') IS NULL
            THROW 50400, N'motivo es obligatorio', 1;
        IF @prioridad IS NULL
            THROW 50400, N'prioridad es obligatorio', 1;
        IF @prioridad NOT IN (N'Normal', N'Alta', N'Urgente')
            THROW 50400, N'prioridad inválido', 1;
        IF @destino_integrado IS NULL
            THROW 50400, N'destino_integrado es obligatorio', 1;
        DECLARE @id_prioridad int = (SELECT id_prioridad FROM dbo.ts_prioridad WHERE nombre = @prioridad);
        IF @id_prioridad IS NULL
            THROW 50400, N'Prioridad ausente del catálogo', 1;
        INSERT dbo.ts_derivacion (uuid, id_caso, modulo_destino, motivo, destino_integrado, id_prioridad)
        VALUES (@uuid, @id_caso, @modulo_destino, @motivo, @destino_integrado, @id_prioridad);
        IF @destino_integrado = 1
        INSERT dbo.ts_salida(tipo, datos, nota) VALUES ('Modulo.Derivacion', @datos, NULL);
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-17
CREATE OR ALTER PROCEDURE dbo.patch_ts_actualizar_derivacion
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @estado varchar(12),
    @respuesta varchar(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '200', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @estado AS estado, @respuesta AS respuesta
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso FROM dbo.ts_derivacion WHERE uuid = @uuid;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE id_caso = @id_caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.ts_derivacion WITH (UPDLOCK, HOLDLOCK) WHERE uuid = @uuid)
            THROW 50404, N'Registro no encontrado', 1;
        IF @estado IS NULL
            THROW 50400, N'estado es obligatorio', 1;
        IF @estado NOT IN (N'Confirmada', N'Rechazada')
            THROW 50400, N'estado inválido', 1;
        IF NULLIF(LTRIM(RTRIM(@respuesta)), '') IS NULL
            THROW 50400, N'respuesta es obligatorio', 1;
        IF EXISTS (SELECT 1 FROM dbo.ts_derivacion WHERE uuid = @uuid AND estado <> 'EnGestion')
            THROW 50409, N'La derivación ya tiene respuesta', 1;
        UPDATE dbo.ts_derivacion
        SET estado = @estado,
            respuesta = @respuesta
        WHERE uuid = @uuid;
        IF @estado = 'Rechazada'
        INSERT dbo.ts_salida(tipo, datos, nota) VALUES ('TrabajoSocial.DerivacionRechazada', @datos, NULL);
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-18
CREATE OR ALTER PROCEDURE dbo.post_ts_registrar_plan_egreso
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @caso uniqueidentifier,
    @fecha_probable_alta date,
    @necesidades varchar(1000),
    @acciones varchar(1000)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '201', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @caso AS caso, @fecha_probable_alta AS fecha_probable_alta, @necesidades AS necesidades, @acciones AS acciones
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE uuid = @caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF @estado_caso <> 'Abierto'
            THROW 50409, N'El caso está cerrado', 1;
        IF @fecha_probable_alta IS NULL
            THROW 50400, N'fecha_probable_alta es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@necesidades)), '') IS NULL
            THROW 50400, N'necesidades es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@acciones)), '') IS NULL
            THROW 50400, N'acciones es obligatorio', 1;
        IF EXISTS (SELECT 1 FROM dbo.ts_plan_egreso WITH (UPDLOCK, HOLDLOCK) WHERE id_caso = @id_caso)
            THROW 50409, N'Ya existe plan para el caso', 1;
        INSERT dbo.ts_plan_egreso (uuid, id_caso, fecha_probable_alta, necesidades, acciones, estado)
        VALUES (@uuid, @id_caso, @fecha_probable_alta, @necesidades, @acciones, 'PlanRegistrado');
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-19
CREATE OR ALTER PROCEDURE dbo.patch_ts_actualizar_apoyo_egreso
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @estado varchar(16),
    @pendientes varchar(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '200', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @estado AS estado, @pendientes AS pendientes
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso FROM dbo.ts_plan_egreso WHERE uuid = @uuid;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE id_caso = @id_caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.ts_plan_egreso WITH (UPDLOCK, HOLDLOCK) WHERE uuid = @uuid)
            THROW 50404, N'Registro no encontrado', 1;
        IF @estado IS NULL
            THROW 50400, N'estado es obligatorio', 1;
        IF @estado NOT IN (N'ApoyoConfirmado', N'ConPendientes')
            THROW 50400, N'estado inválido', 1;
        IF @estado = 'ConPendientes' AND NULLIF(LTRIM(RTRIM(@pendientes)), '') IS NULL
            THROW 50400, N'Detalla los pendientes', 1;
        UPDATE dbo.ts_plan_egreso
        SET estado = @estado,
            pendientes = @pendientes
        WHERE uuid = @uuid;
        INSERT dbo.ts_salida(tipo, datos, nota) VALUES ('Piso.EstadoEgreso', (SELECT @uuid AS [plan], @paciente_caso AS paciente, @estado AS estado, @pendientes AS pendientes, @datos AS detalle FOR JSON PATH, WITHOUT_ARRAY_WRAPPER), NULL);
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-20
CREATE OR ALTER PROCEDURE dbo.post_ts_registrar_seguimiento
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @caso uniqueidentifier,
    @tipo varchar(12),
    @medio varchar(40),
    @resultado varchar(500),
    @pendientes varchar(500),
    @proximo_contacto datetime2,
    @revision_citas varchar(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '201', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @caso AS caso, @tipo AS tipo, @medio AS medio, @resultado AS resultado, @pendientes AS pendientes, @proximo_contacto AS proximo_contacto, @revision_citas AS revision_citas
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE uuid = @caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF @estado_caso <> 'Abierto'
            THROW 50409, N'El caso está cerrado', 1;
        IF @tipo IS NULL
            THROW 50400, N'tipo es obligatorio', 1;
        IF @tipo NOT IN (N'Estancia', N'PostEgreso')
            THROW 50400, N'tipo inválido', 1;
        IF NULLIF(LTRIM(RTRIM(@medio)), '') IS NULL
            THROW 50400, N'medio es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@resultado)), '') IS NULL
            THROW 50400, N'resultado es obligatorio', 1;
        INSERT dbo.ts_seguimiento (uuid, id_caso, tipo, medio, resultado, pendientes, proximo_contacto, revision_citas)
        VALUES (@uuid, @id_caso, @tipo, @medio, @resultado, @pendientes, @proximo_contacto, @revision_citas);
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-21
CREATE OR ALTER PROCEDURE dbo.post_ts_registrar_queja
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @caso uniqueidentifier,
    @paciente int,
    @tipo_incidente varchar(80),
    @area_involucrada varchar(120),
    @involucrados varchar(250),
    @anonima bit,
    @fecha_incidente datetime2
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '201', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @caso AS caso, @paciente AS paciente, @tipo_incidente AS tipo_incidente, @area_involucrada AS area_involucrada, @involucrados AS involucrados, @anonima AS anonima, @fecha_incidente AS fecha_incidente
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE uuid = @caso;
        IF @caso IS NOT NULL AND @id_caso IS NULL
            THROW 50404, N'Caso no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF NULLIF(LTRIM(RTRIM(@tipo_incidente)), '') IS NULL
            THROW 50400, N'tipo_incidente es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@area_involucrada)), '') IS NULL
            THROW 50400, N'area_involucrada es obligatorio', 1;
        IF @anonima IS NULL
            THROW 50400, N'anonima es obligatorio', 1;
        IF @fecha_incidente IS NULL
            THROW 50400, N'fecha_incidente es obligatorio', 1;
        IF @paciente IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.paciente_paciente WHERE id_paciente = @paciente)
            THROW 50404, N'Paciente no encontrado', 1;
        IF @id_caso IS NOT NULL AND @paciente IS NOT NULL AND @paciente <> @paciente_caso
            THROW 50409, N'El paciente no corresponde al caso', 1;
        IF @anonima = 0 AND COALESCE(@paciente, @paciente_caso) IS NULL
            THROW 50400, N'Se requiere paciente afectado', 1;
        INSERT dbo.ts_queja (uuid, id_caso, tipo_incidente, area_involucrada, involucrados, anonima, fecha_incidente, id_paciente)
        VALUES (@uuid, @id_caso, @tipo_incidente, @area_involucrada, @involucrados, @anonima, @fecha_incidente, COALESCE(@paciente, @paciente_caso));
        INSERT dbo.ts_salida(tipo, datos, nota) VALUES ('Coordinacion.QuejaAbierta', (SELECT @uuid AS queja FOR JSON PATH, WITHOUT_ARRAY_WRAPPER), NULL);
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-22
CREATE OR ALTER PROCEDURE dbo.patch_ts_actualizar_gestion_queja
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @estado varchar(12),
    @resolucion varchar(1000),
    @acciones varchar(1000),
    @comunicacion varchar(500),
    @escalada bit
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '200', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @estado AS estado, @resolucion AS resolucion, @acciones AS acciones, @comunicacion AS comunicacion, @escalada AS escalada
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso FROM dbo.ts_queja WHERE uuid = @uuid;
        IF @id_caso IS NULL AND @coordinador = 0 AND NOT EXISTS (
            SELECT 1 FROM dbo.ts_operacion
            WHERE operacion = @uuid AND procedimiento = 'post_ts_registrar_queja' AND actor = @actor)
            THROW 50404, N'Queja no encontrada', 1;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE id_caso = @id_caso;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.ts_queja WITH (UPDLOCK, HOLDLOCK) WHERE uuid = @uuid)
            THROW 50404, N'Registro no encontrado', 1;
        IF @estado IS NULL
            THROW 50400, N'estado es obligatorio', 1;
        IF @estado NOT IN (N'EnAtencion', N'Resuelta')
            THROW 50400, N'estado inválido', 1;
        IF NULLIF(LTRIM(RTRIM(@acciones)), '') IS NULL
            THROW 50400, N'acciones es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@comunicacion)), '') IS NULL
            THROW 50400, N'comunicacion es obligatorio', 1;
        IF @escalada IS NULL
            THROW 50400, N'escalada es obligatorio', 1;
        IF EXISTS (SELECT 1 FROM dbo.ts_queja WHERE uuid = @uuid AND estado = 'Resuelta')
            THROW 50409, N'La queja ya fue resuelta', 1;
        IF @estado = 'Resuelta' AND NULLIF(LTRIM(RTRIM(@resolucion)), '') IS NULL
            THROW 50400, N'Indica la resolución', 1;
        UPDATE dbo.ts_queja
        SET estado = @estado,
            resolucion = @resolucion,
            acciones = @acciones,
            comunicacion = @comunicacion,
            escalada = @escalada,
            fecha_cierre = CASE WHEN @estado = 'Resuelta' THEN SYSUTCDATETIME() END
        WHERE uuid = @uuid;
        INSERT dbo.ts_salida(tipo, datos, nota) VALUES ('TrabajoSocial.GestionQueja', @datos, NULL);
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-23
CREATE OR ALTER PROCEDURE dbo.post_ts_registrar_intervencion_crisis
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @caso uniqueidentifier,
    @situacion varchar(1000),
    @involucrados varchar(250),
    @acompanamiento varchar(500),
    @acuerdos varchar(500),
    @proximo_contacto datetime2
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '201', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @caso AS caso, @situacion AS situacion, @involucrados AS involucrados, @acompanamiento AS acompanamiento, @acuerdos AS acuerdos, @proximo_contacto AS proximo_contacto
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE uuid = @caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF @estado_caso <> 'Abierto'
            THROW 50409, N'El caso está cerrado', 1;
        IF NULLIF(LTRIM(RTRIM(@situacion)), '') IS NULL
            THROW 50400, N'situacion es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@acompanamiento)), '') IS NULL
            THROW 50400, N'acompanamiento es obligatorio', 1;
        INSERT dbo.ts_intervencion_crisis (uuid, id_caso, situacion, involucrados, acompanamiento, acuerdos, proximo_contacto, tipo_intervencion)
        VALUES (@uuid, @id_caso, @situacion, @involucrados, @acompanamiento, @acuerdos, @proximo_contacto, 'Crisis');
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-24
CREATE OR ALTER PROCEDURE dbo.post_ts_registrar_contacto_familiar
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @caso uniqueidentifier,
    @medio varchar(40),
    @fecha_accion datetime2,
    @resultado_contacto varchar(500),
    @familiar_responsable varchar(200),
    @datos_contacto varchar(250)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '201', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @caso AS caso, @medio AS medio, @fecha_accion AS fecha_accion, @resultado_contacto AS resultado_contacto, @familiar_responsable AS familiar_responsable, @datos_contacto AS datos_contacto
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE uuid = @caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF @estado_caso <> 'Abierto'
            THROW 50409, N'El caso está cerrado', 1;
        IF NULLIF(LTRIM(RTRIM(@medio)), '') IS NULL
            THROW 50400, N'medio es obligatorio', 1;
        IF @fecha_accion IS NULL
            THROW 50400, N'fecha_accion es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@resultado_contacto)), '') IS NULL
            THROW 50400, N'resultado_contacto es obligatorio', 1;
        IF (@familiar_responsable IS NULL AND @datos_contacto IS NOT NULL) OR (@familiar_responsable IS NOT NULL AND NULLIF(LTRIM(RTRIM(@datos_contacto)), '') IS NULL)
            THROW 50400, N'Registra nombre y datos al localizar al familiar', 1;
        INSERT dbo.ts_intervencion_crisis (uuid, id_caso, medio, fecha_accion, resultado_contacto, familiar_responsable, datos_contacto, tipo_intervencion)
        VALUES (@uuid, @id_caso, @medio, @fecha_accion, @resultado_contacto, @familiar_responsable, @datos_contacto, 'ContactoFamiliar');
        IF @familiar_responsable IS NOT NULL
        BEGIN
            DECLARE @contacto nvarchar(max) = (SELECT @familiar_responsable AS nombre, @datos_contacto AS contacto FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
        DECLARE @nota uniqueidentifier = NEWID();
        INSERT dbo.ts_nota_social(uuid, id_paciente, id_caso, tipo, contenido, autor)
        VALUES (@nota, @paciente_caso, @id_caso, 'ContactoFamiliar', @contacto, @nombre_actor);
        INSERT dbo.ts_salida(tipo, datos, nota) VALUES ('Expediente.Nota', (SELECT @nota AS uuid, @paciente_caso AS paciente, 'ContactoFamiliar' AS tipo, @contacto AS contenido, @nombre_actor AS autor FOR JSON PATH, WITHOUT_ARRAY_WRAPPER), @nota);
        INSERT dbo.ts_salida(tipo, datos, nota) VALUES ('Modulo.FamiliarLocalizado', @datos, NULL);
        END;
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-25
CREATE OR ALTER PROCEDURE dbo.post_ts_registrar_identificacion
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @caso uniqueidentifier,
    @situacion varchar(1000),
    @acuerdos varchar(500),
    @identidad_confirmada_ref varchar(200)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '201', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @caso AS caso, @situacion AS situacion, @acuerdos AS acuerdos, @identidad_confirmada_ref AS identidad_confirmada_ref
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE uuid = @caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF @estado_caso <> 'Abierto'
            THROW 50409, N'El caso está cerrado', 1;
        IF NULLIF(LTRIM(RTRIM(@situacion)), '') IS NULL
            THROW 50400, N'situacion es obligatorio', 1;
        INSERT dbo.ts_intervencion_crisis (uuid, id_caso, situacion, acuerdos, identidad_confirmada_ref, tipo_intervencion)
        VALUES (@uuid, @id_caso, @situacion, @acuerdos, @identidad_confirmada_ref, 'Identificacion');
        IF @identidad_confirmada_ref IS NOT NULL
        INSERT dbo.ts_salida(tipo, datos, nota) VALUES ('Expediente.ValidarIdentidad', @datos, NULL);
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-26
CREATE OR ALTER PROCEDURE dbo.post_ts_registrar_aviso_autoridad
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @caso uniqueidentifier,
    @tipo_caso varchar(80),
    @autoridad varchar(120),
    @fecha_hora datetime2,
    @medio varchar(60),
    @numero_oficio varchar(60),
    @quien_recibe varchar(200),
    @oficio_ref varchar(200)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '201', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @caso AS caso, @tipo_caso AS tipo_caso, @autoridad AS autoridad, @fecha_hora AS fecha_hora, @medio AS medio, @numero_oficio AS numero_oficio, @quien_recibe AS quien_recibe, @oficio_ref AS oficio_ref
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE uuid = @caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF @estado_caso <> 'Abierto'
            THROW 50409, N'El caso está cerrado', 1;
        IF NULLIF(LTRIM(RTRIM(@tipo_caso)), '') IS NULL
            THROW 50400, N'tipo_caso es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@autoridad)), '') IS NULL
            THROW 50400, N'autoridad es obligatorio', 1;
        IF @fecha_hora IS NULL
            THROW 50400, N'fecha_hora es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@medio)), '') IS NULL
            THROW 50400, N'medio es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@numero_oficio)), '') IS NULL
            THROW 50400, N'numero_oficio es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@quien_recibe)), '') IS NULL
            THROW 50400, N'quien_recibe es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@oficio_ref)), '') IS NULL
            THROW 50400, N'oficio_ref es obligatorio', 1;
        INSERT dbo.ts_aviso_autoridad (uuid, id_caso, tipo_caso, autoridad, fecha_hora, medio, numero_oficio, quien_recibe, oficio_ref)
        VALUES (@uuid, @id_caso, @tipo_caso, @autoridad, @fecha_hora, @medio, @numero_oficio, @quien_recibe, @oficio_ref);
        UPDATE dbo.ts_caso_social SET es_medico_legal = 1 WHERE id_caso = @id_caso;
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-26
CREATE OR ALTER PROCEDURE dbo.patch_ts_actualizar_aviso_autoridad
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @respuesta varchar(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '200', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @respuesta AS respuesta
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso FROM dbo.ts_aviso_autoridad WHERE uuid = @uuid;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE id_caso = @id_caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.ts_aviso_autoridad WITH (UPDLOCK, HOLDLOCK) WHERE uuid = @uuid)
            THROW 50404, N'Registro no encontrado', 1;
        IF NULLIF(LTRIM(RTRIM(@respuesta)), '') IS NULL
            THROW 50400, N'respuesta es obligatorio', 1;
        UPDATE dbo.ts_aviso_autoridad
        SET respuesta = @respuesta
        WHERE uuid = @uuid;
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-27
CREATE OR ALTER PROCEDURE dbo.post_ts_registrar_atencion_defuncion
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @caso uniqueidentifier,
    @situacion varchar(1000),
    @acompanamiento varchar(500),
    @acuerdos varchar(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '201', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @caso AS caso, @situacion AS situacion, @acompanamiento AS acompanamiento, @acuerdos AS acuerdos
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE uuid = @caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF @estado_caso <> 'Abierto'
            THROW 50409, N'El caso está cerrado', 1;
        IF NULLIF(LTRIM(RTRIM(@situacion)), '') IS NULL
            THROW 50400, N'situacion es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@acompanamiento)), '') IS NULL
            THROW 50400, N'acompanamiento es obligatorio', 1;
        INSERT dbo.ts_intervencion_crisis (uuid, id_caso, situacion, acompanamiento, acuerdos, tipo_intervencion)
        VALUES (@uuid, @id_caso, @situacion, @acompanamiento, @acuerdos, 'Defuncion');
        DECLARE @cierre table(codigo varchar(3), mensaje varchar(500));
        INSERT @cierre EXEC dbo.patch_caso_social @uuid = @caso, @estado = 'Cerrado', @motivo_cierre = 'Defunción';
        IF NOT EXISTS (SELECT 1 FROM @cierre WHERE codigo = '200')
            THROW 50409, N'No se pudo cerrar el caso', 1;
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-28
CREATE OR ALTER PROCEDURE dbo.patch_ts_actualizar_egreso_sin_red
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @estado varchar(16),
    @pendientes varchar(500),
    @alternativa_interna varchar(500),
    @traslado varchar(500),
    @fecha_egreso datetime2
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '200', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @estado AS estado, @pendientes AS pendientes, @alternativa_interna AS alternativa_interna, @traslado AS traslado, @fecha_egreso AS fecha_egreso
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso FROM dbo.ts_plan_egreso WHERE uuid = @uuid;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE id_caso = @id_caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.ts_plan_egreso WITH (UPDLOCK, HOLDLOCK) WHERE uuid = @uuid)
            THROW 50404, N'Registro no encontrado', 1;
        IF @estado IS NULL
            THROW 50400, N'estado es obligatorio', 1;
        IF @estado NOT IN (N'ApoyoConfirmado', N'ConPendientes')
            THROW 50400, N'estado inválido', 1;
        IF @estado = 'ConPendientes' AND NULLIF(LTRIM(RTRIM(@pendientes)), '') IS NULL
            THROW 50400, N'Detalla los pendientes', 1;
        IF @estado = 'ApoyoConfirmado' AND (NULLIF(LTRIM(RTRIM(@alternativa_interna)), '') IS NULL OR @fecha_egreso IS NULL OR NULLIF(LTRIM(RTRIM(@traslado)), '') IS NULL)
            THROW 50400, N'Indica alternativa interna, traslado y fecha', 1;
        IF @estado = 'ConPendientes' AND @fecha_egreso IS NOT NULL
            THROW 50400, N'El egreso con pendientes todavía no se registra como efectuado', 1;
        UPDATE dbo.ts_plan_egreso
        SET estado = @estado,
            pendientes = @pendientes,
            alternativa_interna = @alternativa_interna,
            traslado = @traslado,
            fecha_egreso = @fecha_egreso
        WHERE uuid = @uuid;
        INSERT dbo.ts_salida(tipo, datos, nota) VALUES ('Piso.EstadoEgreso', (SELECT @uuid AS [plan], @paciente_caso AS paciente, @estado AS estado, @pendientes AS pendientes, @datos AS detalle FOR JSON PATH, WITHOUT_ARRAY_WRAPPER), NULL);
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-29
CREATE OR ALTER PROCEDURE dbo.post_ts_registrar_informe_social
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @caso uniqueidentifier,
    @complemento nvarchar(max)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '201', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @caso AS caso, @complemento AS complemento
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE uuid = @caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF NULLIF(LTRIM(RTRIM(@complemento)), '') IS NULL
            THROW 50400, N'complemento es obligatorio', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.ts_valoracion WHERE id_caso = @id_caso) AND NOT EXISTS (SELECT 1 FROM dbo.ts_estudio_socioeconomico WHERE id_caso = @id_caso)
            THROW 50409, N'Se requiere valoración o estudio', 1;
        DECLARE @informe nvarchar(max) = (
            SELECT JSON_QUERY((SELECT tipo, condiciones_familiares, condiciones_sociales, condiciones_culturales, fecha
                               FROM dbo.ts_valoracion WHERE id_caso = @id_caso FOR JSON PATH)) AS valoraciones,
                   JSON_QUERY((SELECT n.nombre AS nivel, e.estado, e.vivienda, e.ocupacion, e.fecha
                               FROM dbo.ts_estudio_socioeconomico e LEFT JOIN dbo.ts_nivel_socioeconomico n ON n.id_nivel = e.id_nivel
                               WHERE e.id_caso = @id_caso FOR JSON PATH)) AS estudios,
                   JSON_QUERY((SELECT necesidades, acciones, estado, pendientes FROM dbo.ts_plan_egreso
                               WHERE id_caso = @id_caso FOR JSON PATH)) AS planes_egreso,
                   JSON_QUERY((SELECT tipo, estado, avance FROM dbo.ts_tramite WHERE id_caso = @id_caso FOR JSON PATH)) AS tramites,
                   JSON_QUERY((SELECT situacion, acompanamiento, acuerdos, fecha FROM dbo.ts_intervencion_crisis
                               WHERE id_caso = @id_caso FOR JSON PATH)) AS intervenciones,
                   JSON_QUERY((SELECT tipo, medio, resultado, pendientes, fecha FROM dbo.ts_seguimiento
                               WHERE id_caso = @id_caso FOR JSON PATH)) AS seguimientos,
                   @complemento AS complemento
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
        INSERT dbo.ts_informe_social (uuid, id_caso, id_empleado, contenido, complemento)
        VALUES (@uuid, @id_caso, @id_actor, @informe, @complemento);
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-34
CREATE OR ALTER PROCEDURE dbo.post_ts_registrar_nota_social
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @caso uniqueidentifier,
    @paciente int,
    @tipo varchar(50),
    @contenido nvarchar(max)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '201', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @caso AS caso, @paciente AS paciente, @tipo AS tipo, @contenido AS contenido
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE uuid = @caso;
        IF @caso IS NOT NULL AND @id_caso IS NULL
            THROW 50404, N'Caso no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF @paciente IS NULL
            THROW 50400, N'paciente es obligatorio', 1;
        IF @tipo IS NULL
            THROW 50400, N'tipo es obligatorio', 1;
        IF @tipo NOT IN (N'TrabajoSocial', N'EstudioSocioeconomico', N'Clasificacion', N'Informe', N'Cierre', N'ContactoFamiliar', N'EgresoRn')
            THROW 50400, N'tipo inválido', 1;
        IF NULLIF(LTRIM(RTRIM(@contenido)), '') IS NULL
            THROW 50400, N'contenido es obligatorio', 1;
        IF @paciente IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.paciente_paciente WHERE id_paciente = @paciente)
            THROW 50404, N'Paciente no encontrado', 1;
        IF @id_caso IS NOT NULL AND @paciente IS NOT NULL AND @paciente <> @paciente_caso
            THROW 50409, N'El paciente no corresponde al caso', 1;
        INSERT dbo.ts_nota_social (uuid, id_caso, tipo, contenido, id_paciente, autor)
        VALUES (@uuid, @id_caso, @tipo, @contenido, @paciente, @nombre_actor);
        INSERT dbo.ts_salida(tipo, datos, nota) VALUES ('Expediente.Nota', (SELECT @uuid AS uuid, @paciente AS paciente, @tipo AS tipo, @contenido AS contenido, @nombre_actor AS autor FOR JSON PATH, WITHOUT_ARRAY_WRAPPER), @uuid);
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-42
CREATE OR ALTER PROCEDURE dbo.post_ts_registrar_validacion_prequirurgica
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @paciente int,
    @cirugia_ref varchar(60),
    @urgente bit,
    @donadores_exigidos int,
    @clasificacion_vigente bit,
    @insumos_gestionados bit,
    @familiar_responsable bit,
    @motivos varchar(500)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '201', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @paciente AS paciente, @cirugia_ref AS cirugia_ref, @clasificacion_vigente AS clasificacion_vigente, @insumos_gestionados AS insumos_gestionados, @familiar_responsable AS familiar_responsable, @motivos AS motivos
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        IF @paciente IS NULL
            THROW 50400, N'paciente es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@cirugia_ref)), '') IS NULL
            THROW 50400, N'cirugia_ref es obligatorio', 1;
        IF @urgente IS NULL
            THROW 50400, N'urgente es obligatorio', 1;
        IF @clasificacion_vigente IS NULL
            THROW 50400, N'clasificacion_vigente es obligatorio', 1;
        IF @insumos_gestionados IS NULL
            THROW 50400, N'insumos_gestionados es obligatorio', 1;
        IF @familiar_responsable IS NULL
            THROW 50400, N'familiar_responsable es obligatorio', 1;
        IF @paciente IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.paciente_paciente WHERE id_paciente = @paciente)
            THROW 50404, N'Paciente no encontrado', 1;
        IF @donadores_exigidos IS NULL OR @donadores_exigidos < 0
            THROW 50400, N'Cantidad de donadores exigidos inválida', 1;
        DECLARE @aptos int = (
            SELECT COUNT(DISTINCT r.referencia) FROM dbo.ts_gestion_donadores d WITH (UPDLOCK, HOLDLOCK)
            JOIN dbo.ts_caso_social c ON c.id_caso = d.id_caso
            JOIN dbo.ts_resultado_donador r ON r.id_gestion_donadores = d.id_gestion_donadores
            WHERE c.id_paciente = @paciente AND d.cirugia_ref = @cirugia_ref AND r.resultado = 'Apto'
        );
        DECLARE @incompletos bit = CASE WHEN @aptos < @donadores_exigidos THEN 1 ELSE 0 END;
        DECLARE @dictamen varchar(18) = CASE
            WHEN @urgente = 1 THEN 'AptoConPendientes'
            WHEN @clasificacion_vigente = 1 AND @insumos_gestionados = 1 AND @familiar_responsable = 1 AND @incompletos = 0 THEN 'Apto'
            ELSE 'NoApto' END;
        DECLARE @motivos_final varchar(500) = LEFT(CONCAT(
            CASE WHEN @incompletos = 1 THEN 'Donadores incompletos. ' ELSE '' END,
            CASE WHEN @clasificacion_vigente = 0 THEN 'Clasificación pendiente. ' ELSE '' END,
            CASE WHEN @insumos_gestionados = 0 THEN 'Insumos pendientes. ' ELSE '' END,
            CASE WHEN @familiar_responsable = 0 THEN 'Familiar responsable pendiente. ' ELSE '' END,
            @motivos), 500);
        INSERT dbo.ts_validacion_prequirurgica (uuid, cirugia_ref, motivos, id_paciente, id_empleado, dictamen)
        VALUES (@uuid, @cirugia_ref, NULLIF(@motivos_final, ''), @paciente, @id_actor, @dictamen);
        INSERT dbo.ts_salida(tipo, datos, nota) VALUES ('Quirofano.Dictamen', (SELECT @uuid AS uuid, @paciente AS paciente, @cirugia_ref AS cirugiaRef, @dictamen AS dictamen, @motivos_final AS motivos FOR JSON PATH, WITHOUT_ARRAY_WRAPPER), NULL);
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-47
CREATE OR ALTER PROCEDURE dbo.post_ts_registrar_formato_egreso_rn
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @paciente_madre int,
    @paciente_bebe int,
    @solicitado_por varchar(50),
    @quien_recibe varchar(200)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '201', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @paciente_madre AS paciente_madre, @paciente_bebe AS paciente_bebe, @solicitado_por AS solicitado_por, @quien_recibe AS quien_recibe
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        IF @paciente_madre IS NULL
            THROW 50400, N'paciente_madre es obligatorio', 1;
        IF @paciente_bebe IS NULL
            THROW 50400, N'paciente_bebe es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@solicitado_por)), '') IS NULL
            THROW 50400, N'solicitado_por es obligatorio', 1;
        IF NULLIF(LTRIM(RTRIM(@quien_recibe)), '') IS NULL
            THROW 50400, N'quien_recibe es obligatorio', 1;
        IF @paciente_madre IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.paciente_paciente WHERE id_paciente = @paciente_madre)
            THROW 50404, N'Paciente no encontrado', 1;
        IF @paciente_bebe IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.paciente_paciente WHERE id_paciente = @paciente_bebe)
            THROW 50404, N'Paciente no encontrado', 1;
        IF @paciente_madre = @paciente_bebe
            THROW 50400, N'Madre y recién nacido deben ser distintos', 1;
        IF EXISTS (SELECT 1 FROM dbo.ts_formato_egreso_rn WITH (UPDLOCK, HOLDLOCK) WHERE id_paciente_bebe = @paciente_bebe)
            THROW 50409, N'El recién nacido ya tiene formato', 1;
        INSERT dbo.ts_formato_egreso_rn (uuid, solicitado_por, quien_recibe, id_paciente_madre, id_paciente_bebe, id_empleado, estado)
        VALUES (@uuid, @solicitado_por, @quien_recibe, @paciente_madre, @paciente_bebe, @id_actor, 'Generado');
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-29
CREATE OR ALTER PROCEDURE dbo.patch_ts_firmar_informe_social
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit,
    @complemento nvarchar(max)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '200', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor, @complemento AS complemento
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        DECLARE @id_caso int, @paciente_caso int, @estado_caso varchar(10), @responsable int;
        SELECT @id_caso = id_caso FROM dbo.ts_informe_social WHERE uuid = @uuid;
        SELECT @id_caso = id_caso, @paciente_caso = id_paciente, @estado_caso = estado,
               @responsable = id_empleado_responsable
        FROM dbo.ts_caso_social WITH (UPDLOCK, HOLDLOCK)
        WHERE id_caso = @id_caso;
        IF @paciente_caso IS NULL
            THROW 50404, N'Caso o gestión no encontrado', 1;
        IF @id_caso IS NOT NULL AND @coordinador = 0 AND ISNULL(@responsable, 0) <> @id_actor
            THROW 50404, N'Caso no encontrado', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.ts_informe_social WITH (UPDLOCK, HOLDLOCK) WHERE uuid = @uuid)
            THROW 50404, N'Registro no encontrado', 1;
        IF NULLIF(LTRIM(RTRIM(@complemento)), '') IS NULL
            THROW 50400, N'complemento es obligatorio', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.ts_informe_social WHERE uuid = @uuid AND firmado = 0 AND id_empleado = @id_actor AND ISJSON(contenido) = 1)
            THROW 50409, N'Solo el autor puede firmar un informe social pendiente', 1;
        UPDATE dbo.ts_informe_social
        SET firmado = 1,
            complemento = @complemento,
            contenido = JSON_MODIFY(contenido, '$.complemento', @complemento)
        WHERE uuid = @uuid;
        DECLARE @firmado nvarchar(max) = (SELECT contenido FROM dbo.ts_informe_social WHERE uuid = @uuid);
        DECLARE @nota uniqueidentifier = NEWID();
        INSERT dbo.ts_nota_social(uuid, id_paciente, id_caso, tipo, contenido, autor)
        VALUES (@nota, @paciente_caso, @id_caso, 'Informe', @firmado, @nombre_actor);
        INSERT dbo.ts_salida(tipo, datos, nota) VALUES ('Expediente.Nota', (SELECT @nota AS uuid, @paciente_caso AS paciente, 'Informe' AS tipo, @firmado AS contenido, @nombre_actor AS autor FOR JSON PATH, WITHOUT_ARRAY_WRAPPER), @nota);
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-47
CREATE OR ALTER PROCEDURE dbo.patch_ts_firmar_formato_egreso_rn
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '200', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        IF NOT EXISTS (SELECT 1 FROM dbo.ts_formato_egreso_rn WITH (UPDLOCK, HOLDLOCK) WHERE uuid = @uuid)
            THROW 50404, N'Registro no encontrado', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.ts_formato_egreso_rn WHERE uuid = @uuid AND id_empleado = @id_actor AND firmado = 0 AND estado = 'Generado')
            THROW 50409, N'Solo el autor puede firmar un formato pendiente', 1;
        UPDATE dbo.ts_formato_egreso_rn
        SET estado = 'Firmado',
            firmado = 1
        WHERE uuid = @uuid;
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO

-- CU-47
CREATE OR ALTER PROCEDURE dbo.patch_ts_autorizar_formato_egreso_rn
    @operacion uniqueidentifier, @uuid uniqueidentifier, @actor uniqueidentifier, @coordinador bit
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @codigo varchar(3) = '200', @mensaje nvarchar(2048) = N'Guardado';
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado
    WHERE uuid = @actor AND estado = 'Activo';
    IF @id_actor IS NULL
    BEGIN
        SELECT '404' AS Codigo, N'Empleado activo no encontrado' AS Mensaje, @uuid AS Uuid;
        RETURN;
    END;

    DECLARE @datos nvarchar(max) = (SELECT @uuid AS uuid, @actor AS actor
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES);
    DECLARE @huella binary(32) = HASHBYTES('SHA2_256', @datos);
    DECLARE @procedimiento sysname = OBJECT_NAME(@@PROCID);
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @previo binary(32), @sp sysname, @previo_codigo varchar(3);
        SELECT @previo = huella, @sp = procedimiento, @previo_codigo = codigo
        FROM dbo.ts_operacion WITH (UPDLOCK, HOLDLOCK) WHERE operacion = @operacion;
        IF @previo IS NOT NULL
        BEGIN
            IF @previo <> @huella OR @sp <> @procedimiento
                THROW 50409, N'La clave ya se usó para otra solicitud', 1;
            COMMIT;
            SELECT @previo_codigo AS Codigo, N'Operación ya registrada' AS Mensaje, @uuid AS Uuid;
            RETURN;
        END;
        IF NOT EXISTS (SELECT 1 FROM dbo.ts_formato_egreso_rn WITH (UPDLOCK, HOLDLOCK) WHERE uuid = @uuid)
            THROW 50404, N'Registro no encontrado', 1;
        IF @coordinador = 0 OR NOT EXISTS (SELECT 1 FROM dbo.ts_formato_egreso_rn WHERE uuid = @uuid AND firmado = 1 AND autorizado = 0 AND id_empleado <> @id_actor)
            THROW 50409, N'Se requiere firma y un coordinador distinto del autor', 1;
        UPDATE dbo.ts_formato_egreso_rn
        SET estado = 'Autorizado',
            autorizado = 1,
            id_coordinador = @id_actor
        WHERE uuid = @uuid;
        INSERT dbo.ts_salida(tipo, datos, nota) VALUES ('Piso.FormatoAutorizado', (SELECT uuid, id_paciente_madre AS madre, id_paciente_bebe AS bebe, quien_recibe AS receptor, estado FROM dbo.ts_formato_egreso_rn WHERE uuid = @uuid FOR JSON PATH, WITHOUT_ARRAY_WRAPPER), NULL);
        DECLARE @paciente_caso int, @id_caso int, @formato nvarchar(max);
        SELECT @paciente_caso = id_paciente_bebe,
               @formato = (SELECT t.uuid AS formato, t.quien_recibe AS receptor FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
        FROM dbo.ts_formato_egreso_rn t WHERE uuid = @uuid;
        DECLARE @nota uniqueidentifier = NEWID();
        INSERT dbo.ts_nota_social(uuid, id_paciente, id_caso, tipo, contenido, autor)
        VALUES (@nota, @paciente_caso, @id_caso, 'EgresoRn', @formato, @nombre_actor);
        INSERT dbo.ts_salida(tipo, datos, nota) VALUES ('Expediente.Nota', (SELECT @nota AS uuid, @paciente_caso AS paciente, 'EgresoRn' AS tipo, @formato AS contenido, @nombre_actor AS autor FOR JSON PATH, WITHOUT_ARRAY_WRAPPER), @nota);
        INSERT dbo.ts_operacion(operacion, recurso, procedimiento, actor, huella, codigo)
        VALUES (@operacion, @uuid, @procedimiento, @actor, @huella, @codigo);
        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        IF ERROR_NUMBER() NOT IN (50400, 50404, 50409, 2601, 2627) THROW;
        SET @codigo = CASE ERROR_NUMBER() WHEN 50400 THEN '400' WHEN 50404 THEN '404' ELSE '409' END;
        SET @mensaje = CASE WHEN ERROR_NUMBER() IN (2601,2627) THEN N'El recurso ya existe' ELSE ERROR_MESSAGE() END;
    END CATCH;
    SELECT @codigo AS Codigo, @mensaje AS Mensaje, @uuid AS Uuid;
END;
GO
