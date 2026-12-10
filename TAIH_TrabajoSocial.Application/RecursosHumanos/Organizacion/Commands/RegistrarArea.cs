using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-03: alta de área/servicio dentro del organigrama.
public record RegistrarAreaCommand(
    string Nombre,
    string? Tipo,
    Guid? AreaPadre,
    Guid? Jefe) : IRequest<RespuestaEntity?>;

public class RegistrarAreaHandler : IRequestHandler<RegistrarAreaCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public RegistrarAreaHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(RegistrarAreaCommand c, CancellationToken ct)
    {
        if (!c.Nombre.TieneTexto()) return Respuestas.Invalida(MensajesValidacion.NombreRequerido);
        return _write.Organizacion.RegistrarArea(c);
    }
}
