using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Lecturas de turnos, asistencia e incidencias.
public interface IJornadaLectura
{
    Task<List<TurnoEntity>> GetTurnos();
    Task<List<AsignacionTurnoEntity>> GetRolTurnos(ObtenerRolTurnosQuery filtro);
    Task<List<AsistenciaEntity>> GetAsistencia(ObtenerAsistenciaQuery filtro);
    Task<List<IncidenciaEntity>> GetIncidencias(Guid? empleado, string? estado);
}
