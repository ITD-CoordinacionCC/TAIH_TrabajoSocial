using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Test.Fakes;

// Implementacion en memoria de ICasos: no toca BD ni SP.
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

    public Task<List<CasoEntity>> GetTodos(string? estado)
        => Task.FromResult(_casos.Where(c => estado == null || c.Estado == estado).ToList());

    // nuevo miembro de ICasos (CU-14): para el test basta una lista vacia
    public Task<List<HistorialEventoEntity>> GetHistorial(Guid caso)
        => Task.FromResult(new List<HistorialEventoEntity>());

    public Task<RespuestaEntity?> Post(int idPaciente, string? episodio, string? origen, Guid? empleado)
        => Task.FromResult(_respuestaPost);

    public Task<RespuestaEntity?> Patch(Guid uuid, string? estado, string? motivoCierre)
        => Task.FromResult<RespuestaEntity?>(null);
}