using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Roles por módulo: cada módulo consulta qué roles tiene permitidos.
public record ObtenerRolesModuloQuery(Guid? Area) : IRequest<List<RolModuloEntity>>;

public class ObtenerRolesModuloHandler : IRequestHandler<ObtenerRolesModuloQuery, List<RolModuloEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerRolesModuloHandler(IRepositoryRead read) => _read = read;

    public Task<List<RolModuloEntity>> Handle(ObtenerRolesModuloQuery q, CancellationToken ct)
        => _read.Organizacion.GetRolesPorModulo(q.Area);
}
