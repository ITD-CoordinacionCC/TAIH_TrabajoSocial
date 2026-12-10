using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-03: organigrama (áreas con su área padre, jefe y personal activo).
public record ObtenerAreasQuery(bool? Activa) : IRequest<List<AreaEntity>>;

public class ObtenerAreasHandler : IRequestHandler<ObtenerAreasQuery, List<AreaEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerAreasHandler(IRepositoryRead read) => _read = read;

    public Task<List<AreaEntity>> Handle(ObtenerAreasQuery q, CancellationToken ct)
        => _read.Organizacion.GetAreas(q.Activa);
}
