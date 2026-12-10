using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-02: alta de puesto con su rol de acceso.
public record RegistrarPuestoCommand(
    string Nombre,
    string Rol,
    string? Descripcion) : IRequest<RespuestaEntity?>;

public class RegistrarPuestoHandler : IRequestHandler<RegistrarPuestoCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public RegistrarPuestoHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(RegistrarPuestoCommand c, CancellationToken ct)
    {
        if (!c.Nombre.TieneTexto()) return Respuestas.Invalida(MensajesValidacion.NombreRequerido);
        if (!c.Rol.TieneTexto()) return Respuestas.Invalida(MensajesValidacion.RolRequerido);
        return _write.Organizacion.RegistrarPuesto(c);
    }
}
