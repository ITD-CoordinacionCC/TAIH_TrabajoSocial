using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Piso -> consultar el estado de su solicitud por nuestro folio.
// Lee de la PRIMARIA (vía _write) porque la tabla no está replicada y queremos read-after-write.
public record ObtenerSolicitudIntervencionQuery(string Folio) : IRequest<SolicitudIntervencionEntity?>;

public class ObtenerSolicitudIntervencionHandler
    : IRequestHandler<ObtenerSolicitudIntervencionQuery, SolicitudIntervencionEntity?>
{
    private readonly IRepositoryWrite _write;
    public ObtenerSolicitudIntervencionHandler(IRepositoryWrite write) => _write = write;

    public Task<SolicitudIntervencionEntity?> Handle(ObtenerSolicitudIntervencionQuery q, CancellationToken ct)
        => _write.SolicitudesIntervencion.GetPorFolio(q.Folio);
}
