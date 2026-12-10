using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-03: editar área o inactivarla (Activa = false). Las áreas no se eliminan.
public record ActualizarAreaCommand(
    Guid Uuid,
    string? Nombre,
    string? Tipo,
    Guid? AreaPadre,
    Guid? Jefe,
    bool? Activa) : IRequest<RespuestaEntity?>;

public class ActualizarAreaHandler : IRequestHandler<ActualizarAreaCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public ActualizarAreaHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(ActualizarAreaCommand c, CancellationToken ct)
    {
        var hayCambios = c.Nombre.TieneTexto() || c.Tipo.TieneTexto()
            || new[] { c.AreaPadre, c.Jefe }.Any(id => id.HasValue) || c.Activa.HasValue;
        if (!hayCambios) return Respuestas.Invalida(MensajesValidacion.SinCambios);
        return _write.Organizacion.ActualizarArea(c);
    }
}
