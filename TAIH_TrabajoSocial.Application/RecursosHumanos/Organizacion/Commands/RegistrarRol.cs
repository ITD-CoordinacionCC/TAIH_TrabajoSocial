using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Alta de un rol en el catálogo de roles del hospital.
public record RegistrarRolCommand(
    string Nombre,
    string? Descripcion) : IRequest<RespuestaEntity?>;

public class RegistrarRolHandler : IRequestHandler<RegistrarRolCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public RegistrarRolHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(RegistrarRolCommand c, CancellationToken ct)
    {
        if (!c.Nombre.TieneTexto()) return Respuestas.Invalida(MensajesValidacion.NombreRequerido);
        return _write.Organizacion.RegistrarRol(c);
    }
}
