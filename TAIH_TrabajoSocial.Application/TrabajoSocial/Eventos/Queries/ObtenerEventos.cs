using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-37 a CU-40: avisos recibidos, filtrables por tipo y por atendidos/pendientes.
public record ObtenerEventosQuery(string? Tipo, bool? Procesado) : IRequest<List<EventoRecibidoEntity>>;

public class ObtenerEventosHandler : IRequestHandler<ObtenerEventosQuery, List<EventoRecibidoEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerEventosHandler(IRepositoryRead read) => _read = read;

    public Task<List<EventoRecibidoEntity>> Handle(ObtenerEventosQuery q, CancellationToken ct)
    {
        var tipo = q.Tipo.TryEnum(out TipoEventoRecibido valor) ? valor.ToString().ACamelCase() : null;
        return _read.Eventos.Get(tipo, q.Procesado);
    }
}
