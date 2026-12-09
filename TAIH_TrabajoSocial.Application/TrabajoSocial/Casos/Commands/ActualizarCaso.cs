using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public record ActualizarCasoCommand(
    Guid Uuid,
    EstadoCaso? Estado,
    string? MotivoCierre) : IRequest<RespuestaEntity?>;

public class ActualizarCasoHandler : IRequestHandler<ActualizarCasoCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public ActualizarCasoHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(ActualizarCasoCommand c, CancellationToken ct)
        => _write.Casos.Patch(c.Uuid, c.Estado?.ToString(), c.MotivoCierre);
}
