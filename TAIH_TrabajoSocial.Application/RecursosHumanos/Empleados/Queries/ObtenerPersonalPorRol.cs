using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Piso: GET /api/personal?rol=ENFERMERIA -> lista de personal de ese rol.
// Rol vacío/nulo => todo el personal activo. El match es insensible a mayúsculas/acentos (en el SP).
public record ObtenerPersonalPorRolQuery(string? Rol) : IRequest<List<PersonalRolEntity>>;

public class ObtenerPersonalPorRolHandler : IRequestHandler<ObtenerPersonalPorRolQuery, List<PersonalRolEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerPersonalPorRolHandler(IRepositoryRead read) => _read = read;

    public Task<List<PersonalRolEntity>> Handle(ObtenerPersonalPorRolQuery q, CancellationToken ct)
        => _read.Empleados.GetPersonalPorRol(q.Rol);
}
