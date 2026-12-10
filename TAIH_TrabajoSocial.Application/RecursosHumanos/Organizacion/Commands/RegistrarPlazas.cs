using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-02: crear N plazas de un puesto en un área.
public record RegistrarPlazasCommand(
    Guid Puesto,
    Guid Area,
    int Cantidad) : IRequest<RespuestaEntity?>;

public class RegistrarPlazasHandler : IRequestHandler<RegistrarPlazasCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public RegistrarPlazasHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(RegistrarPlazasCommand c, CancellationToken ct)
    {
        if (c.Cantidad < 1) return Respuestas.Invalida(MensajesValidacion.CantidadInvalida);
        return _write.Organizacion.RegistrarPlazas(c);
    }
}
