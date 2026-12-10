using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public interface IJornadaEscritura
{
    Task<RespuestaEntity?> AsignarTurno(AsignarTurnoCommand asignacion);
    Task<RespuestaEntity?> RegistrarAsistencia(RegistrarAsistenciaCommand registro);
    Task<RespuestaEntity?> RegistrarIncidencia(RegistrarIncidenciaCommand incidencia);
    Task<RespuestaEntity?> ResolverIncidencia(Guid uuid, string estado);
}
