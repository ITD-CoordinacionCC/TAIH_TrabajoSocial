using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Bandeja: lista de solicitudes de intervención recibidas (opcional por estado).
public record ListarSolicitudesIntervencionQuery(string? Estado) : IRequest<List<SolicitudIntervencionEntity>>;

public class ListarSolicitudesIntervencionHandler
    : IRequestHandler<ListarSolicitudesIntervencionQuery, List<SolicitudIntervencionEntity>>
{
    private readonly IRepositoryWrite _write;   // la tabla vive en la primaria
    public ListarSolicitudesIntervencionHandler(IRepositoryWrite write) => _write = write;

    public Task<List<SolicitudIntervencionEntity>> Handle(ListarSolicitudesIntervencionQuery q, CancellationToken ct)
        => _write.SolicitudesIntervencion.GetTodas(q.Estado);
}
