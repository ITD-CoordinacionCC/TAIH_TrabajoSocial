using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Puerto hacia OTROS módulos (Expediente, Consulta Externa, Quirófano).
// Hoy la implementación es un STUB con datos simulados; cuando esos módulos
// expongan su API REST, se cambia la implementación en Infraestructura
// sin tocar los handlers (eso es lo que compra Clean Architecture).
public interface IIntegracionExterna
{
    Task<PacienteExternoDto?> ObtenerDatosPaciente(int idPaciente);               // CU-32 (Expediente)
    Task<InfoClinicaDto?> ObtenerInfoClinica(int idPaciente);                     // CU-33 (Expediente)
    Task<List<CitaDto>> ObtenerCitas(int idPaciente);                             // CU-35 (Consulta Externa)
    Task<ProgramacionQuirurgicaDto?> ObtenerProgramacionQuirurgica(int idPaciente); // CU-36 (Quirófano)
}
