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
