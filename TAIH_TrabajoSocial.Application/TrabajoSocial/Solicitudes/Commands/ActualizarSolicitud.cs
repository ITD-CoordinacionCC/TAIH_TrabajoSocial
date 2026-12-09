using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public record ActualizarSolicitudCommand(
    Guid Uuid,
    EstadoSolicitud? Estado,
    Guid? Empleado,
    string? Respuesta) : IRequest<RespuestaEntity?>;

public class ActualizarSolicitudHandler : IRequestHandler<ActualizarSolicitudCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public ActualizarSolicitudHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(ActualizarSolicitudCommand c, CancellationToken ct)
        => _write.Solicitudes.Patch(c.Uuid, c.Estado?.ToString(), c.Empleado, c.Respuesta);
}
