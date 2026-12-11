using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Consumo hacia Consulta Externa: citas y asistencia del paciente (CU-35).
public interface IConsultaExternaClient
{
    Task<List<CitaDto>> ObtenerCitas(Guid pacienteUuid);
}
