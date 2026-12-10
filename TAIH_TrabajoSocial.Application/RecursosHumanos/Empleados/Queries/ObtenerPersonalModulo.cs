using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-10: personal activo por servicio (get_personal_x_modulo). Lista vacía si no hay personal.
public record ObtenerPersonalModuloQuery(Guid Area) : IRequest<List<PersonalModuloEntity>>;

public class ObtenerPersonalModuloHandler : IRequestHandler<ObtenerPersonalModuloQuery, List<PersonalModuloEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerPersonalModuloHandler(IRepositoryRead read) => _read = read;

    public Task<List<PersonalModuloEntity>> Handle(ObtenerPersonalModuloQuery q, CancellationToken ct)
        => _read.Empleados.GetPorModulo(q.Area);
}
