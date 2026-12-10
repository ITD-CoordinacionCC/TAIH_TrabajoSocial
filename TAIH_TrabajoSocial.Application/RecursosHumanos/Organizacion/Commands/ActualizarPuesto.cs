using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-02: editar puesto o inactivarlo (Activo = false). Un puesto en uso no se elimina.
public record ActualizarPuestoCommand(
    Guid Uuid,
    string? Nombre,
    string? Rol,
    string? Descripcion,
    bool? Activo) : IRequest<RespuestaEntity?>;

public class ActualizarPuestoHandler : IRequestHandler<ActualizarPuestoCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public ActualizarPuestoHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(ActualizarPuestoCommand c, CancellationToken ct)
    {
        var hayCambios = new[] { c.Nombre, c.Rol, c.Descripcion }.Any(valor => valor.TieneTexto()) || c.Activo.HasValue;
        if (!hayCambios) return Respuestas.Invalida(MensajesValidacion.SinCambios);
        return _write.Organizacion.ActualizarPuesto(c);
    }
}
