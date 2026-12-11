using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public record ObtenerCasosQuery(int IdPaciente) : IRequest<List<CasoEntity>>;

public class ObtenerCasosHandler : IRequestHandler<ObtenerCasosQuery, List<CasoEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerCasosHandler(IRepositoryRead read) => _read = read;

    public Task<List<CasoEntity>> Handle(ObtenerCasosQuery request, CancellationToken ct)
        => _read.Casos.GetPorPaciente(request.IdPaciente);
}

// Lista todos los casos (con datos de paciente) para elegir sin escribir el ID.
public record ObtenerTodosCasosQuery(string? Estado) : IRequest<List<CasoEntity>>;

public class ObtenerTodosCasosHandler : IRequestHandler<ObtenerTodosCasosQuery, List<CasoEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerTodosCasosHandler(IRepositoryRead read) => _read = read;

    public Task<List<CasoEntity>> Handle(ObtenerTodosCasosQuery request, CancellationToken ct)
        => _read.Casos.GetTodos(request.Estado);
}
