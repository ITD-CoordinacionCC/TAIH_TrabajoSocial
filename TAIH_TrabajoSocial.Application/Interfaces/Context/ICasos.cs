using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public interface ICasos
{
    Task<List<CasoEntity>> GetPorPaciente(int idPaciente);
    Task<RespuestaEntity?> Post(int idPaciente, string? episodio, string? origen, Guid? empleado);
    Task<RespuestaEntity?> Patch(Guid uuid, string? estado, string? motivoCierre);
}
