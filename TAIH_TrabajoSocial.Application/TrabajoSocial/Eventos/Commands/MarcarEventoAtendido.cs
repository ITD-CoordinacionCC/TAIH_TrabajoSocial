using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-37 a CU-40: Trabajo Social marca el aviso como atendido.
public record MarcarEventoAtendidoCommand(Guid Uuid) : IRequest<RespuestaEntity?>;

public class MarcarEventoAtendidoHandler : IRequestHandler<MarcarEventoAtendidoCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public MarcarEventoAtendidoHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(MarcarEventoAtendidoCommand c, CancellationToken ct)
        => _write.Eventos.MarcarAtendido(c.Uuid);
}
