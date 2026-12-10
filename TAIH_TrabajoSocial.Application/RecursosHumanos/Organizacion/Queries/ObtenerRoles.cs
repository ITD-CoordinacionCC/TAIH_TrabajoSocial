using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Catálogo de roles del hospital (administrado por RH).
public record ObtenerRolesQuery : IRequest<List<CatalogoEntity>>;

public class ObtenerRolesHandler : IRequestHandler<ObtenerRolesQuery, List<CatalogoEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerRolesHandler(IRepositoryRead read) => _read = read;

    public Task<List<CatalogoEntity>> Handle(ObtenerRolesQuery q, CancellationToken ct)
        => _read.Organizacion.GetRoles();
}
