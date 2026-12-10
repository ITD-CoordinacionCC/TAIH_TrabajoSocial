using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-46: consulta de prioridades y niveles socioeconómicos.
public record ObtenerPrioridadesQuery : IRequest<List<CatalogoEntity>>;
public record ObtenerNivelesQuery : IRequest<List<CatalogoEntity>>;

public class ObtenerPrioridadesHandler : IRequestHandler<ObtenerPrioridadesQuery, List<CatalogoEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerPrioridadesHandler(IRepositoryRead read) => _read = read;

    public Task<List<CatalogoEntity>> Handle(ObtenerPrioridadesQuery q, CancellationToken ct)
        => _read.Catalogos.GetPrioridades();
}

public class ObtenerNivelesHandler : IRequestHandler<ObtenerNivelesQuery, List<CatalogoEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerNivelesHandler(IRepositoryRead read) => _read = read;

    public Task<List<CatalogoEntity>> Handle(ObtenerNivelesQuery q, CancellationToken ct)
        => _read.Catalogos.GetNiveles();
}
