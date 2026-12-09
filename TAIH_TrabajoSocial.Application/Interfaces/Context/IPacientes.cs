using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public interface IPacientes
{
    Task<List<PacienteEntity>> Get(int? idPaciente);
}
