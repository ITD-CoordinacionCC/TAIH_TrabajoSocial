using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Roles por módulo: RH asigna qué roles se permiten en cada módulo (área).
public record AsignarRolModuloCommand(
    Guid Area,
    string Rol) : IRequest<RespuestaEntity?>;

public class AsignarRolModuloHandler : IRequestHandler<AsignarRolModuloCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public AsignarRolModuloHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(AsignarRolModuloCommand c, CancellationToken ct)
    {
        if (!c.Rol.TieneTexto()) return Respuestas.Invalida(MensajesValidacion.RolRequerido);
        return _write.Organizacion.AsignarRolModulo(c);
    }
}
