using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-02: plazas por puesto y área (totales, ocupadas y libres).
public record ObtenerPlazasQuery(Guid? Puesto, Guid? Area) : IRequest<List<PlazaEntity>>;

public class ObtenerPlazasHandler : IRequestHandler<ObtenerPlazasQuery, List<PlazaEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerPlazasHandler(IRepositoryRead read) => _read = read;

    public Task<List<PlazaEntity>> Handle(ObtenerPlazasQuery q, CancellationToken ct)
        => _read.Organizacion.GetPlazas(q.Puesto, q.Area);
}
