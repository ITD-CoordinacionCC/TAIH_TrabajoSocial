using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Test.Fakes;

// Implementacion en memoria de ICasos: no toca BD ni SP.
// Sirve para probar los handlers de forma aislada (unit test puro).
public class FakeCasos : ICasos
{
    private readonly List<CasoEntity> _casos;
    private readonly RespuestaEntity? _respuestaPost;

    public FakeCasos(List<CasoEntity>? casos = null, RespuestaEntity? respuestaPost = null)
    {
        _casos = casos ?? new List<CasoEntity>();
        _respuestaPost = respuestaPost;
    }

    public Task<List<CasoEntity>> GetPorPaciente(int idPaciente)
        => Task.FromResult(_casos.Where(c => c.IdPaciente == idPaciente).ToList());

    public Task<RespuestaEntity?> Post(int idPaciente, string? episodio, string? origen, Guid? empleado)
        => Task.FromResult(_respuestaPost);

    public Task<RespuestaEntity?> Patch(Guid uuid, string? estado, string? motivoCierre)
        => Task.FromResult<RespuestaEntity?>(null);
}
