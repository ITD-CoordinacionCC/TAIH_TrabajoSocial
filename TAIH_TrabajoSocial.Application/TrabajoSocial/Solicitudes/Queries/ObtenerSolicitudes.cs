using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public record ObtenerSolicitudesQuery(string? Estado) : IRequest<List<SolicitudEntity>>;

public class ObtenerSolicitudesHandler : IRequestHandler<ObtenerSolicitudesQuery, List<SolicitudEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerSolicitudesHandler(IRepositoryRead read) => _read = read;

    public Task<List<SolicitudEntity>> Handle(ObtenerSolicitudesQuery request, CancellationToken ct)
        => _read.Solicitudes.Get(request.Estado, null);
}
