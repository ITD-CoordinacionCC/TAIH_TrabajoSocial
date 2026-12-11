-- CU-13
CREATE OR ALTER PROCEDURE dbo.get_ts_orientacion
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo';
    SELECT t.uuid AS Uuid, c.uuid AS Caso, c.id_paciente AS Paciente, t.fecha AS Fecha,
           t.dirigido_a AS DirigidoA,
           t.tema AS Tema,
           t.contenido AS Contenido,
           t.material_entregado AS MaterialEntregado
    FROM dbo.ts_orientacion t
    JOIN dbo.ts_caso_social c ON c.id_caso = t.id_caso
    
    
    WHERE @id_actor IS NOT NULL
      AND (@uuid IS NULL OR t.uuid = @uuid)
      AND (@caso IS NULL OR c.uuid = @caso)
      AND (@paciente IS NULL OR c.id_paciente = @paciente)
      AND (@desde IS NULL OR t.fecha >= @desde)
      AND (@hasta IS NULL OR t.fecha < @hasta)
      AND (@cirugiaRef IS NULL)
      AND (@coordinador = 1 OR c.id_empleado_responsable = @id_actor)
    ORDER BY t.fecha DESC, t.uuid
    OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-15
CREATE OR ALTER PROCEDURE dbo.get_ts_gestion_donadores
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo';
    SELECT t.uuid AS Uuid, c.uuid AS Caso, c.id_paciente AS Paciente, t.fecha AS Fecha,
           t.cirugia_ref AS CirugiaRef,
           t.donadores_requeridos AS DonadoresRequeridos,
           t.fecha_limite AS FechaLimite,
           t.estado AS Estado,
           avance.Aptos AS Aptos,
           CONVERT(bit, CASE WHEN t.fecha_limite < CONVERT(date, SYSUTCDATETIME()) AND avance.Aptos < t.donadores_requeridos THEN 1 ELSE 0 END) AS Vencido
    FROM dbo.ts_gestion_donadores t
    JOIN dbo.ts_caso_social c ON c.id_caso = t.id_caso
    
    CROSS APPLY (SELECT COUNT(*) AS Aptos FROM dbo.ts_resultado_donador d
        WHERE d.id_gestion_donadores = t.id_gestion_donadores AND d.resultado = 'Apto') avance
    WHERE @id_actor IS NOT NULL
      AND (@uuid IS NULL OR t.uuid = @uuid)
      AND (@caso IS NULL OR c.uuid = @caso)
      AND (@paciente IS NULL OR c.id_paciente = @paciente)
      AND (@desde IS NULL OR t.fecha >= @desde)
      AND (@hasta IS NULL OR t.fecha < @hasta)
      AND (@cirugiaRef IS NULL OR t.cirugia_ref = @cirugiaRef)
      AND (@coordinador = 1 OR c.id_empleado_responsable = @id_actor)
    ORDER BY t.fecha DESC, t.uuid
    OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-15
CREATE OR ALTER PROCEDURE dbo.get_ts_resultado_donador
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50, @gestion uniqueidentifier = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo';
    SELECT t.uuid AS Uuid, c.uuid AS Caso, c.id_paciente AS Paciente, t.fecha AS Fecha,
           t.referencia AS Referencia,
           t.resultado AS Resultado
    FROM dbo.ts_resultado_donador t
    JOIN dbo.ts_gestion_donadores g ON g.id_gestion_donadores = t.id_gestion_donadores
    JOIN dbo.ts_caso_social c ON c.id_caso = g.id_caso
    
    
    WHERE @id_actor IS NOT NULL
      AND (@uuid IS NULL OR t.uuid = @uuid)
      AND (@caso IS NULL OR c.uuid = @caso)
      AND (@paciente IS NULL OR c.id_paciente = @paciente)
      AND (@desde IS NULL OR t.fecha >= @desde)
      AND (@hasta IS NULL OR t.fecha < @hasta)
      AND (@cirugiaRef IS NULL OR g.cirugia_ref = @cirugiaRef)
      AND (@coordinador = 1 OR c.id_empleado_responsable = @id_actor)
      AND g.uuid = @gestion
    ORDER BY t.fecha DESC, t.uuid
    OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-16
CREATE OR ALTER PROCEDURE dbo.get_ts_tramite
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo';
    SELECT t.uuid AS Uuid, c.uuid AS Caso, c.id_paciente AS Paciente, t.fecha AS Fecha,
           t.tipo AS Tipo,
           t.area_responsable AS AreaResponsable,
           t.fecha_compromiso AS FechaCompromiso,
           t.estado AS Estado,
           t.avance AS Avance,
           CONVERT(bit, CASE WHEN t.estado = 'EnGestion' AND t.fecha_compromiso < CONVERT(date, SYSUTCDATETIME()) THEN 1 ELSE 0 END) AS Vencido
    FROM dbo.ts_tramite t
    JOIN dbo.ts_caso_social c ON c.id_caso = t.id_caso
    
    
    WHERE @id_actor IS NOT NULL
      AND (@uuid IS NULL OR t.uuid = @uuid)
      AND (@caso IS NULL OR c.uuid = @caso)
      AND (@paciente IS NULL OR c.id_paciente = @paciente)
      AND (@desde IS NULL OR t.fecha >= @desde)
      AND (@hasta IS NULL OR t.fecha < @hasta)
      AND (@cirugiaRef IS NULL)
      AND (@coordinador = 1 OR c.id_empleado_responsable = @id_actor)
    ORDER BY t.fecha DESC, t.uuid
    OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-17
CREATE OR ALTER PROCEDURE dbo.get_ts_derivacion
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo';
    SELECT t.uuid AS Uuid, c.uuid AS Caso, c.id_paciente AS Paciente, t.fecha AS Fecha,
           t.modulo_destino AS ModuloDestino,
           t.motivo AS Motivo,
           pr.nombre AS Prioridad,
           t.estado AS Estado,
           t.respuesta AS Respuesta,
           t.destino_integrado AS DestinoIntegrado
    FROM dbo.ts_derivacion t
    JOIN dbo.ts_caso_social c ON c.id_caso = t.id_caso
    LEFT JOIN dbo.ts_prioridad pr ON pr.id_prioridad = t.id_prioridad
    
    WHERE @id_actor IS NOT NULL
      AND (@uuid IS NULL OR t.uuid = @uuid)
      AND (@caso IS NULL OR c.uuid = @caso)
      AND (@paciente IS NULL OR c.id_paciente = @paciente)
      AND (@desde IS NULL OR t.fecha >= @desde)
      AND (@hasta IS NULL OR t.fecha < @hasta)
      AND (@cirugiaRef IS NULL)
      AND (@coordinador = 1 OR c.id_empleado_responsable = @id_actor)
    ORDER BY t.fecha DESC, t.uuid
    OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-18
CREATE OR ALTER PROCEDURE dbo.get_ts_plan_egreso
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo';
    SELECT t.uuid AS Uuid, c.uuid AS Caso, c.id_paciente AS Paciente, t.fecha AS Fecha,
           t.fecha_probable_alta AS FechaProbableAlta,
           t.necesidades AS Necesidades,
           t.acciones AS Acciones,
           t.estado AS Estado,
           t.pendientes AS Pendientes,
           t.alternativa_interna AS AlternativaInterna,
           t.traslado AS Traslado,
           t.fecha_egreso AS FechaEgreso,
           t.folio_solicitud_equipo AS FolioSolicitudEquipo
    FROM dbo.ts_plan_egreso t
    JOIN dbo.ts_caso_social c ON c.id_caso = t.id_caso
    
    
    WHERE @id_actor IS NOT NULL
      AND (@uuid IS NULL OR t.uuid = @uuid)
      AND (@caso IS NULL OR c.uuid = @caso)
      AND (@paciente IS NULL OR c.id_paciente = @paciente)
      AND (@desde IS NULL OR t.fecha >= @desde)
      AND (@hasta IS NULL OR t.fecha < @hasta)
      AND (@cirugiaRef IS NULL)
      AND (@coordinador = 1 OR c.id_empleado_responsable = @id_actor)
    ORDER BY t.fecha DESC, t.uuid
    OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-20
CREATE OR ALTER PROCEDURE dbo.get_ts_seguimiento
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo';
    SELECT t.uuid AS Uuid, c.uuid AS Caso, c.id_paciente AS Paciente, t.fecha AS Fecha,
           t.tipo AS Tipo,
           t.medio AS Medio,
           t.resultado AS Resultado,
           t.pendientes AS Pendientes,
           t.proximo_contacto AS ProximoContacto,
           t.revision_citas AS RevisionCitas
    FROM dbo.ts_seguimiento t
    JOIN dbo.ts_caso_social c ON c.id_caso = t.id_caso
    
    
    WHERE @id_actor IS NOT NULL
      AND (@uuid IS NULL OR t.uuid = @uuid)
      AND (@caso IS NULL OR c.uuid = @caso)
      AND (@paciente IS NULL OR c.id_paciente = @paciente)
      AND (@desde IS NULL OR t.fecha >= @desde)
      AND (@hasta IS NULL OR t.fecha < @hasta)
      AND (@cirugiaRef IS NULL)
      AND (@coordinador = 1 OR c.id_empleado_responsable = @id_actor)
    ORDER BY t.fecha DESC, t.uuid
    OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-21
CREATE OR ALTER PROCEDURE dbo.get_ts_queja
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo';
    SELECT t.uuid AS Uuid, c.uuid AS Caso, COALESCE(t.id_paciente, c.id_paciente) AS Paciente, t.fecha_apertura AS Fecha,
           t.tipo_incidente AS TipoIncidente,
           t.area_involucrada AS AreaInvolucrada,
           t.involucrados AS Involucrados,
           t.anonima AS Anonima,
           t.fecha_incidente AS FechaIncidente,
           t.estado AS Estado,
           t.resolucion AS Resolucion,
           t.acciones AS Acciones,
           t.comunicacion AS Comunicacion,
           t.escalada AS Escalada,
           t.fecha_cierre AS FechaCierre
    FROM dbo.ts_queja t
    LEFT JOIN dbo.ts_caso_social c ON c.id_caso = t.id_caso
    
    
    WHERE @id_actor IS NOT NULL
      AND (@uuid IS NULL OR t.uuid = @uuid)
      AND (@caso IS NULL OR c.uuid = @caso)
      AND (@paciente IS NULL OR COALESCE(t.id_paciente, c.id_paciente) = @paciente)
      AND (@desde IS NULL OR t.fecha_apertura >= @desde)
      AND (@hasta IS NULL OR t.fecha_apertura < @hasta)
      AND (@cirugiaRef IS NULL)
      AND (@coordinador = 1 OR c.id_empleado_responsable = @id_actor OR
          (c.id_caso IS NULL AND EXISTS (SELECT 1 FROM dbo.ts_operacion p
           WHERE p.operacion = t.uuid AND p.procedimiento = 'post_ts_registrar_queja' AND p.actor = @actor)))
    ORDER BY t.fecha_apertura DESC, t.uuid
    OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-23
CREATE OR ALTER PROCEDURE dbo.get_ts_intervencion_crisis
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo';
    SELECT t.uuid AS Uuid, c.uuid AS Caso, c.id_paciente AS Paciente, t.fecha AS Fecha,
           t.situacion AS Situacion,
           t.involucrados AS Involucrados,
           t.acompanamiento AS Acompanamiento,
           t.acuerdos AS Acuerdos,
           t.proximo_contacto AS ProximoContacto
    FROM dbo.ts_intervencion_crisis t
    JOIN dbo.ts_caso_social c ON c.id_caso = t.id_caso
    
    
    WHERE @id_actor IS NOT NULL
      AND (@uuid IS NULL OR t.uuid = @uuid)
      AND (@caso IS NULL OR c.uuid = @caso)
      AND (@paciente IS NULL OR c.id_paciente = @paciente)
      AND (@desde IS NULL OR t.fecha >= @desde)
      AND (@hasta IS NULL OR t.fecha < @hasta)
      AND (@cirugiaRef IS NULL)
      AND (@coordinador = 1 OR c.id_empleado_responsable = @id_actor)
      AND COALESCE(t.tipo_intervencion,'Crisis') = 'Crisis'
    ORDER BY t.fecha DESC, t.uuid
    OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-24
CREATE OR ALTER PROCEDURE dbo.get_ts_contacto_familiar
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo';
    SELECT t.uuid AS Uuid, c.uuid AS Caso, c.id_paciente AS Paciente, t.fecha AS Fecha,
           t.medio AS Medio,
           t.fecha_accion AS FechaAccion,
           t.resultado_contacto AS ResultadoContacto,
           t.familiar_responsable AS FamiliarResponsable,
           t.datos_contacto AS DatosContacto
    FROM dbo.ts_intervencion_crisis t
    JOIN dbo.ts_caso_social c ON c.id_caso = t.id_caso
    
    
    WHERE @id_actor IS NOT NULL
      AND (@uuid IS NULL OR t.uuid = @uuid)
      AND (@caso IS NULL OR c.uuid = @caso)
      AND (@paciente IS NULL OR c.id_paciente = @paciente)
      AND (@desde IS NULL OR t.fecha >= @desde)
      AND (@hasta IS NULL OR t.fecha < @hasta)
      AND (@cirugiaRef IS NULL)
      AND (@coordinador = 1 OR c.id_empleado_responsable = @id_actor)
      AND t.tipo_intervencion='ContactoFamiliar'
    ORDER BY t.fecha DESC, t.uuid
    OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-25
CREATE OR ALTER PROCEDURE dbo.get_ts_identificacion
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo';
    SELECT t.uuid AS Uuid, c.uuid AS Caso, c.id_paciente AS Paciente, t.fecha AS Fecha,
           t.situacion AS Situacion,
           t.acuerdos AS Acuerdos,
           t.identidad_confirmada_ref AS IdentidadConfirmadaRef
    FROM dbo.ts_intervencion_crisis t
    JOIN dbo.ts_caso_social c ON c.id_caso = t.id_caso
    
    
    WHERE @id_actor IS NOT NULL
      AND (@uuid IS NULL OR t.uuid = @uuid)
      AND (@caso IS NULL OR c.uuid = @caso)
      AND (@paciente IS NULL OR c.id_paciente = @paciente)
      AND (@desde IS NULL OR t.fecha >= @desde)
      AND (@hasta IS NULL OR t.fecha < @hasta)
      AND (@cirugiaRef IS NULL)
      AND (@coordinador = 1 OR c.id_empleado_responsable = @id_actor)
      AND t.tipo_intervencion='Identificacion'
    ORDER BY t.fecha DESC, t.uuid
    OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-26
CREATE OR ALTER PROCEDURE dbo.get_ts_aviso_autoridad
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo';
    SELECT t.uuid AS Uuid, c.uuid AS Caso, c.id_paciente AS Paciente, t.fecha AS Fecha,
           t.tipo_caso AS TipoCaso,
           t.autoridad AS Autoridad,
           t.fecha_hora AS FechaHora,
           t.medio AS Medio,
           t.numero_oficio AS NumeroOficio,
           t.quien_recibe AS QuienRecibe,
           t.respuesta AS Respuesta,
           t.oficio_ref AS OficioRef
    FROM dbo.ts_aviso_autoridad t
    JOIN dbo.ts_caso_social c ON c.id_caso = t.id_caso
    
    
    WHERE @id_actor IS NOT NULL
      AND (@uuid IS NULL OR t.uuid = @uuid)
      AND (@caso IS NULL OR c.uuid = @caso)
      AND (@paciente IS NULL OR c.id_paciente = @paciente)
      AND (@desde IS NULL OR t.fecha >= @desde)
      AND (@hasta IS NULL OR t.fecha < @hasta)
      AND (@cirugiaRef IS NULL)
      AND (@coordinador = 1 OR c.id_empleado_responsable = @id_actor)
    ORDER BY t.fecha DESC, t.uuid
    OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-27
CREATE OR ALTER PROCEDURE dbo.get_ts_atencion_defuncion
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo';
    SELECT t.uuid AS Uuid, c.uuid AS Caso, c.id_paciente AS Paciente, t.fecha AS Fecha,
           t.situacion AS Situacion,
           t.acompanamiento AS Acompanamiento,
           t.acuerdos AS Acuerdos
    FROM dbo.ts_intervencion_crisis t
    JOIN dbo.ts_caso_social c ON c.id_caso = t.id_caso
    
    
    WHERE @id_actor IS NOT NULL
      AND (@uuid IS NULL OR t.uuid = @uuid)
      AND (@caso IS NULL OR c.uuid = @caso)
      AND (@paciente IS NULL OR c.id_paciente = @paciente)
      AND (@desde IS NULL OR t.fecha >= @desde)
      AND (@hasta IS NULL OR t.fecha < @hasta)
      AND (@cirugiaRef IS NULL)
      AND (@coordinador = 1 OR c.id_empleado_responsable = @id_actor)
      AND t.tipo_intervencion='Defuncion'
    ORDER BY t.fecha DESC, t.uuid
    OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-29
CREATE OR ALTER PROCEDURE dbo.get_ts_informe_social
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo';
    SELECT t.uuid AS Uuid, c.uuid AS Caso, c.id_paciente AS Paciente, t.fecha_generacion AS Fecha,
           t.contenido AS Contenido,
           t.firmado AS Firmado
    FROM dbo.ts_informe_social t
    JOIN dbo.ts_caso_social c ON c.id_caso = t.id_caso
    
    
    WHERE @id_actor IS NOT NULL
      AND (@uuid IS NULL OR t.uuid = @uuid)
      AND (@caso IS NULL OR c.uuid = @caso)
      AND (@paciente IS NULL OR c.id_paciente = @paciente)
      AND (@desde IS NULL OR t.fecha_generacion >= @desde)
      AND (@hasta IS NULL OR t.fecha_generacion < @hasta)
      AND (@cirugiaRef IS NULL)
      AND (@coordinador = 1 OR c.id_empleado_responsable = @id_actor)
    ORDER BY t.fecha_generacion DESC, t.uuid
    OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-34
CREATE OR ALTER PROCEDURE dbo.get_ts_nota_social
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo';
    SELECT t.uuid AS Uuid, c.uuid AS Caso, COALESCE(t.id_paciente, c.id_paciente) AS Paciente, t.fecha_envio AS Fecha,
           t.tipo AS Tipo,
           t.contenido AS Contenido,
           t.autor AS Autor,
           t.estado_sincronizacion AS EstadoSincronizacion
    FROM dbo.ts_nota_social t
    LEFT JOIN dbo.ts_caso_social c ON c.id_caso = t.id_caso
    
    
    WHERE @id_actor IS NOT NULL
      AND (@uuid IS NULL OR t.uuid = @uuid)
      AND (@caso IS NULL OR c.uuid = @caso)
      AND (@paciente IS NULL OR COALESCE(t.id_paciente, c.id_paciente) = @paciente)
      AND (@desde IS NULL OR t.fecha_envio >= @desde)
      AND (@hasta IS NULL OR t.fecha_envio < @hasta)
      AND (@cirugiaRef IS NULL)
      AND (@coordinador = 1 OR c.id_empleado_responsable = @id_actor OR
          (c.id_caso IS NULL AND EXISTS (SELECT 1 FROM dbo.ts_operacion p
           WHERE p.operacion = t.uuid AND p.procedimiento = 'post_ts_registrar_nota_social' AND p.actor = @actor)
           AND NOT EXISTS (SELECT 1 FROM dbo.ts_caso_social sensible
                           WHERE sensible.id_paciente = t.id_paciente AND sensible.es_medico_legal = 1)))
    ORDER BY t.fecha_envio DESC, t.uuid
    OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-42
CREATE OR ALTER PROCEDURE dbo.get_ts_validacion_prequirurgica
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo';
    SELECT t.uuid AS Uuid, CAST(NULL AS uniqueidentifier) AS Caso, t.id_paciente AS Paciente, t.fecha AS Fecha,
           t.cirugia_ref AS CirugiaRef,
           t.dictamen AS Dictamen,
           t.motivos AS Motivos
    FROM dbo.ts_validacion_prequirurgica t
    
    
    
    WHERE @id_actor IS NOT NULL
      AND (@uuid IS NULL OR t.uuid = @uuid)
      AND (@caso IS NULL OR CAST(NULL AS uniqueidentifier) = @caso)
      AND (@paciente IS NULL OR t.id_paciente = @paciente)
      AND (@desde IS NULL OR t.fecha >= @desde)
      AND (@hasta IS NULL OR t.fecha < @hasta)
      AND (@cirugiaRef IS NULL OR t.cirugia_ref = @cirugiaRef)
      AND (@coordinador = 1 OR t.id_empleado = @id_actor)
    ORDER BY t.fecha DESC, t.uuid
    OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-47
CREATE OR ALTER PROCEDURE dbo.get_ts_formato_egreso_rn
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id_actor int, @nombre_actor varchar(200);
    SELECT @id_actor = id_empleado, @nombre_actor = nombre FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo';
    SELECT t.uuid AS Uuid, CAST(NULL AS uniqueidentifier) AS Caso, t.id_paciente_madre AS Paciente, t.fecha_generacion AS Fecha,
           t.id_paciente_madre AS PacienteMadre,
           t.id_paciente_bebe AS PacienteBebe,
           t.solicitado_por AS SolicitadoPor,
           t.quien_recibe AS QuienRecibe,
           t.estado AS Estado,
           t.firmado AS Firmado,
           t.autorizado AS Autorizado
    FROM dbo.ts_formato_egreso_rn t
    
    
    
    WHERE @id_actor IS NOT NULL
      AND (@uuid IS NULL OR t.uuid = @uuid)
      AND (@caso IS NULL OR CAST(NULL AS uniqueidentifier) = @caso)
      AND (@paciente IS NULL OR t.id_paciente_madre = @paciente OR t.id_paciente_bebe = @paciente)
      AND (@desde IS NULL OR t.fecha_generacion >= @desde)
      AND (@hasta IS NULL OR t.fecha_generacion < @hasta)
      AND (@cirugiaRef IS NULL)
      AND (@coordinador = 1 OR t.id_empleado = @id_actor)
    ORDER BY t.fecha_generacion DESC, t.uuid
    OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-31
CREATE OR ALTER PROCEDURE dbo.get_ts_estudios
    @actor uniqueidentifier, @coordinador bit, @uuid uniqueidentifier = NULL, @caso uniqueidentifier = NULL,
    @paciente int = NULL, @cirugiaRef varchar(60) = NULL, @desde datetime2 = NULL, @hasta datetime2 = NULL,
    @offset int = 0, @limite int = 50
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.uuid AS Uuid, c.uuid AS Caso, c.id_paciente AS Paciente, n.nombre AS Nivel,
           e.estado AS Estado, e.fecha AS Fecha, e.ingreso_familiar AS IngresoFamiliar,
           e.dependientes AS Dependientes, e.vivienda AS Vivienda, e.ocupacion AS Ocupacion,
           e.puntaje AS Puntaje, e.es_provisional AS EsProvisional, e.fecha_vencimiento AS FechaVencimiento
    FROM dbo.ts_estudio_socioeconomico e
    JOIN dbo.ts_caso_social c ON c.id_caso = e.id_caso
    LEFT JOIN dbo.ts_nivel_socioeconomico n ON n.id_nivel = e.id_nivel
    JOIN dbo.rh_empleado actor ON actor.uuid = @actor AND actor.estado = 'Activo'
    WHERE (@coordinador = 1 OR c.id_empleado_responsable = actor.id_empleado)
      AND (@uuid IS NULL OR e.uuid = @uuid) AND (@caso IS NULL OR c.uuid = @caso)
      AND (@paciente IS NULL OR c.id_paciente = @paciente) AND @cirugiaRef IS NULL
      AND (@desde IS NULL OR e.fecha >= @desde) AND (@hasta IS NULL OR e.fecha < @hasta)
    ORDER BY e.fecha DESC, e.uuid OFFSET @offset ROWS FETCH NEXT @limite ROWS ONLY;
END;
GO

-- CU-30
CREATE OR ALTER PROCEDURE dbo.get_ts_estadisticas
    @actor uniqueidentifier, @coordinador bit, @tipo varchar(30), @desde datetime2, @hasta datetime2
AS
BEGIN
    SET NOCOUNT ON;
    IF @coordinador <> 1 OR NOT EXISTS (SELECT 1 FROM dbo.rh_empleado WHERE uuid = @actor AND estado = 'Activo')
        THROW 50404, N'Coordinador activo no encontrado', 1;
    WITH filas AS (
        SELECT 'Apoyos' AS Tipo, 'Donadores' AS Grupo, COALESCE(estado,'SinEstado') AS Estado, fecha AS Fecha,
               CAST(NULL AS float) AS Minutos
        FROM dbo.ts_gestion_donadores
        UNION ALL SELECT 'Apoyos', 'Tramite', estado, fecha, NULL FROM dbo.ts_tramite
        UNION ALL SELECT 'Apoyos', 'Egreso', estado, fecha, NULL FROM dbo.ts_plan_egreso
        UNION ALL SELECT 'Solicitudes', modulo_origen, estado, fecha_recepcion,
            DATEDIFF_BIG(second, fecha_recepcion, fecha_respuesta) / 60.0 FROM dbo.ts_solicitud
        UNION ALL SELECT 'MedicoLegales', 'Caso', estado, fecha_apertura, NULL FROM dbo.ts_caso_social WHERE es_medico_legal = 1
        UNION ALL SELECT 'NivelSocioeconomico', COALESCE(n.nombre,'SinNivel'), e.estado, e.fecha, NULL
            FROM dbo.ts_estudio_socioeconomico e LEFT JOIN dbo.ts_nivel_socioeconomico n ON n.id_nivel = e.id_nivel
        UNION ALL SELECT 'Carga', COALESCE(CONVERT(varchar(36), r.uuid),'SinAsignar'), c.estado, c.fecha_apertura, NULL
            FROM dbo.ts_caso_social c LEFT JOIN dbo.rh_empleado r ON r.id_empleado = c.id_empleado_responsable
    )
    SELECT Grupo, Estado, COUNT(*) AS Total, AVG(Minutos) AS MinutosPromedio
    FROM filas WHERE Tipo = @tipo AND Fecha >= @desde AND Fecha < @hasta
    GROUP BY Grupo, Estado ORDER BY Grupo, Estado;
END;
GO
