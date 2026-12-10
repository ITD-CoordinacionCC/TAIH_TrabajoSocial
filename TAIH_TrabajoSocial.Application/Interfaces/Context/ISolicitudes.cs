using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public interface ISolicitudes
{
    Task<List<SolicitudEntity>> Get(string? estado, Guid? uuid);
    Task<List<SolicitudEntity>> GetBandeja(Guid empleado);                 // CU-06
    Task<RespuestaEntity?> Post(int idPaciente, string moduloOrigen, string? servicio, string? motivo,
                                string prioridad, string? solicitante, string? ubicacion);
    Task<RespuestaEntity?> Patch(Guid uuid, string? estado, Guid? empleado, string? respuesta);
    Task<RespuestaEntity?> PostCanalizacion(Guid clavePaciente, string? servicioOrigen,
                                            string? motivo, string? prioridad);   // ENV-002
}
