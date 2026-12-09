using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-02 — Asignar la solicitud a un trabajador social.
// Reusa patch_solicitud: deja estado = Asignada y fija el empleado responsable.
public record AsignarSolicitudCommand(Guid Uuid, Guid Empleado) : IRequest<RespuestaEntity?>;

public class AsignarSolicitudHandler : IRequestHandler<AsignarSolicitudCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public AsignarSolicitudHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(AsignarSolicitudCommand c, CancellationToken ct)
        => _write.Solicitudes.Patch(c.Uuid, EstadoSolicitud.Asignada.ToString(), c.Empleado, null);
}
