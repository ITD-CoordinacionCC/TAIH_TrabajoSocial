using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-06 — Consultar bandeja de trabajo: solicitudes asignadas a un trabajador
// social, ordenadas por prioridad y luego por antiguedad (RN-05). Lectura -> replica.
public record ObtenerBandejaQuery(Guid Empleado) : IRequest<List<SolicitudEntity>>;

public class ObtenerBandejaHandler : IRequestHandler<ObtenerBandejaQuery, List<SolicitudEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerBandejaHandler(IRepositoryRead read) => _read = read;

    public Task<List<SolicitudEntity>> Handle(ObtenerBandejaQuery request, CancellationToken ct)
        => _read.Solicitudes.GetBandeja(request.Empleado);
}
