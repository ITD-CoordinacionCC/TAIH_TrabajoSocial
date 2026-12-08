-- ====================================================================
--  03-publication.sql  (correr en la PRIMARIA)
--  Habilita la BD para replicación, crea la publicación transaccional,
--  agrega los 35 artículos (todas las tablas tienen PK) e inicia el snapshot.
-- ====================================================================
USE TAIH_TrabajoSocial;
GO
-- 1) Habilitar la base para publicar
EXEC sp_replicationdboption @dbname = N'TAIH_TrabajoSocial', @optname = N'publish', @value = N'true';
GO
-- 2) Publicación transaccional, continua
EXEC sp_addpublication
     @publication = N'TAIH_pub',
     @status = N'active',
     @repl_freq = N'continuous',
     @sync_method = N'concurrent',
     @independent_agent = N'true',
     @allow_push = N'true',
     @allow_pull = N'true',
     @immediate_sync = N'true';
GO
-- 3) Agente de snapshot (bajo demanda)
EXEC sp_addpublication_snapshot @publication = N'TAIH_pub', @frequency_type = 1;
GO
-- 4) Artículos (una tabla = un artículo)
EXEC sp_addarticle @publication='TAIH_pub', @article='rh_rol', @source_owner='dbo', @source_object='rh_rol', @type='logbased', @destination_table='rh_rol', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='rh_area', @source_owner='dbo', @source_object='rh_area', @type='logbased', @destination_table='rh_area', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='rh_puesto', @source_owner='dbo', @source_object='rh_puesto', @type='logbased', @destination_table='rh_puesto', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='rh_empleado', @source_owner='dbo', @source_object='rh_empleado', @type='logbased', @destination_table='rh_empleado', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='rh_plaza', @source_owner='dbo', @source_object='rh_plaza', @type='logbased', @destination_table='rh_plaza', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='rh_rol_por_modulo', @source_owner='dbo', @source_object='rh_rol_por_modulo', @type='logbased', @destination_table='rh_rol_por_modulo', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='rh_turno', @source_owner='dbo', @source_object='rh_turno', @type='logbased', @destination_table='rh_turno', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='rh_asignacion_turno', @source_owner='dbo', @source_object='rh_asignacion_turno', @type='logbased', @destination_table='rh_asignacion_turno', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='rh_asistencia', @source_owner='dbo', @source_object='rh_asistencia', @type='logbased', @destination_table='rh_asistencia', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='rh_incidencia', @source_owner='dbo', @source_object='rh_incidencia', @type='logbased', @destination_table='rh_incidencia', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='rh_movimiento_personal', @source_owner='dbo', @source_object='rh_movimiento_personal', @type='logbased', @destination_table='rh_movimiento_personal', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='paciente_paciente', @source_owner='dbo', @source_object='paciente_paciente', @type='logbased', @destination_table='paciente_paciente', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='paciente_familiar', @source_owner='dbo', @source_object='paciente_familiar', @type='logbased', @destination_table='paciente_familiar', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='paciente_derechohabiencia', @source_owner='dbo', @source_object='paciente_derechohabiencia', @type='logbased', @destination_table='paciente_derechohabiencia', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_prioridad', @source_owner='dbo', @source_object='ts_prioridad', @type='logbased', @destination_table='ts_prioridad', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_nivel_socioeconomico', @source_owner='dbo', @source_object='ts_nivel_socioeconomico', @type='logbased', @destination_table='ts_nivel_socioeconomico', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_solicitud', @source_owner='dbo', @source_object='ts_solicitud', @type='logbased', @destination_table='ts_solicitud', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_caso_social', @source_owner='dbo', @source_object='ts_caso_social', @type='logbased', @destination_table='ts_caso_social', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_valoracion', @source_owner='dbo', @source_object='ts_valoracion', @type='logbased', @destination_table='ts_valoracion', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_factor_riesgo', @source_owner='dbo', @source_object='ts_factor_riesgo', @type='logbased', @destination_table='ts_factor_riesgo', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_estudio_socioeconomico', @source_owner='dbo', @source_object='ts_estudio_socioeconomico', @type='logbased', @destination_table='ts_estudio_socioeconomico', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_orientacion', @source_owner='dbo', @source_object='ts_orientacion', @type='logbased', @destination_table='ts_orientacion', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_tramite', @source_owner='dbo', @source_object='ts_tramite', @type='logbased', @destination_table='ts_tramite', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_derivacion', @source_owner='dbo', @source_object='ts_derivacion', @type='logbased', @destination_table='ts_derivacion', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_plan_egreso', @source_owner='dbo', @source_object='ts_plan_egreso', @type='logbased', @destination_table='ts_plan_egreso', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_seguimiento', @source_owner='dbo', @source_object='ts_seguimiento', @type='logbased', @destination_table='ts_seguimiento', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_queja', @source_owner='dbo', @source_object='ts_queja', @type='logbased', @destination_table='ts_queja', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_intervencion_crisis', @source_owner='dbo', @source_object='ts_intervencion_crisis', @type='logbased', @destination_table='ts_intervencion_crisis', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_aviso_autoridad', @source_owner='dbo', @source_object='ts_aviso_autoridad', @type='logbased', @destination_table='ts_aviso_autoridad', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_informe_social', @source_owner='dbo', @source_object='ts_informe_social', @type='logbased', @destination_table='ts_informe_social', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_gestion_donadores', @source_owner='dbo', @source_object='ts_gestion_donadores', @type='logbased', @destination_table='ts_gestion_donadores', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_validacion_prequirurgica', @source_owner='dbo', @source_object='ts_validacion_prequirurgica', @type='logbased', @destination_table='ts_validacion_prequirurgica', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_formato_egreso_rn', @source_owner='dbo', @source_object='ts_formato_egreso_rn', @type='logbased', @destination_table='ts_formato_egreso_rn', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_nota_social', @source_owner='dbo', @source_object='ts_nota_social', @type='logbased', @destination_table='ts_nota_social', @destination_owner='dbo';
EXEC sp_addarticle @publication='TAIH_pub', @article='ts_evento_recibido', @source_owner='dbo', @source_object='ts_evento_recibido', @type='logbased', @destination_table='ts_evento_recibido', @destination_owner='dbo';
GO
-- 5) Generar el snapshot inicial
EXEC sp_startpublication_snapshot @publication = N'TAIH_pub';
GO
PRINT 'Publicacion TAIH_pub creada con 35 articulos. Espera a que el snapshot termine antes de crear la suscripcion.';
GO
