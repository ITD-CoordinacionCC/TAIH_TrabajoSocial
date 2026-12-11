namespace TAIH_TrabajoSocial.Infraestructura;

// Nombres de los SP de Recursos Humanos e Integración (sin valores en duro en los contextos).
// get_ = lectura (réplica) · post_/patch_ = escritura (primaria).
public static class StoredProcedures
{
    // Empleados
    public const string GetEmpleado = "get_empleado";
    public const string GetPersonalPorUuid = "get_personal_x_uuid";
    public const string GetPersonalPorRol = "get_personal_x_rol";
    public const string GetPersonalPorModulo = "get_personal_x_modulo";
    public const string GetValidarPersonal = "get_validar_personal";
    public const string GetMovimientos = "get_movimientos";
    public const string GetTrabajadoresSociales = "get_trabajadores_sociales";
    public const string PostEmpleado = "post_empleado";
    public const string PatchEmpleado = "patch_empleado";
    public const string PostBajaEmpleado = "post_baja_empleado";
    public const string PostMovimiento = "post_movimiento";

    // Organización
    public const string GetAreas = "get_areas";
    public const string GetPuestos = "get_puestos";
    public const string GetPlazas = "get_plazas";
    public const string GetRoles = "get_roles";
    public const string GetRolesPorModulo = "get_roles_x_modulo";
    public const string PostArea = "post_area";
    public const string PatchArea = "patch_area";
    public const string PostPuesto = "post_puesto";
    public const string PatchPuesto = "patch_puesto";
    public const string PostPlazas = "post_plazas";
    public const string PostRol = "post_rol";
    public const string PostRolModulo = "post_rol_modulo";

    // Jornada
    public const string GetTurnos = "get_turnos";
    public const string GetRolTurnos = "get_rol_turnos";
    public const string GetAsistencia = "get_asistencia";
    public const string GetIncidencias = "get_incidencias";
    public const string PostAsignacionTurno = "post_asignacion_turno";
    public const string PostAsistencia = "post_asistencia";
    public const string PostIncidencia = "post_incidencia";
    public const string PatchIncidencia = "patch_incidencia";

    // Integración
    public const string GetEventosRecibidos = "get_eventos_recibidos";
    public const string PostEventoRecibido = "post_evento_recibido";
    public const string PatchEventoRecibido = "patch_evento_recibido";
    public const string GetEstatusSocial = "get_estatus_social";
    public const string PostSolicitudIntervencion = "post_solicitud_intervencion";
    public const string GetSolicitudIntervencionPorFolio = "get_solicitud_intervencion_x_folio";
    public const string GetSolicitudesIntervencion = "get_solicitudes_intervencion";
    public const string PatchSolicitudIntervencionEstado = "patch_solicitud_intervencion_estado";
    public const string PostAvisoExterno = "post_aviso_externo";
    public const string GetAvisosExternos = "get_avisos_externos";

    // Catálogos (CU-46)
    public const string GetPrioridades = "get_prioridades";
    public const string GetNiveles = "get_niveles_socioeconomicos";
    public const string PostPrioridad = "post_prioridad";
    public const string PatchPrioridad = "patch_prioridad";
    public const string PostNivel = "post_nivel_socioeconomico";
    public const string PatchNivel = "patch_nivel_socioeconomico";
}
