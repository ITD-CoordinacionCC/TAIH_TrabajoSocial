using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-02: catálogo de puestos con su rol y plazas libres.
public record ObtenerPuestosQuery(bool? Activo) : IRequest<List<PuestoEntity>>;

public class ObtenerPuestosHandler : IRequestHandler<ObtenerPuestosQuery, List<PuestoEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerPuestosHandler(IRepositoryRead read) => _read = read;

    public Task<List<PuestoEntity>> Handle(ObtenerPuestosQuery q, CancellationToken ct)
        => _read.Organizacion.GetPuestos(q.Activo);
}
