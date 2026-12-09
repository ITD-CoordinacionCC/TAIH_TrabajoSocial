using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-43 — Consultar estado de una solicitud (reusa get_solicitudes filtrando por uuid).
public record ObtenerEstadoSolicitudQuery(Guid Uuid) : IRequest<SolicitudEntity?>;

public class ObtenerEstadoSolicitudHandler : IRequestHandler<ObtenerEstadoSolicitudQuery, SolicitudEntity?>
{
    private readonly IRepositoryRead _read;
    public ObtenerEstadoSolicitudHandler(IRepositoryRead read) => _read = read;

    public async Task<SolicitudEntity?> Handle(ObtenerEstadoSolicitudQuery request, CancellationToken ct)
    {
        var lista = await _read.Solicitudes.Get(null, request.Uuid);
        return lista.FirstOrDefault();
    }
}
