using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Bandeja: lista de avisos externos recibidos (Urgencias, Piso...).
public record ListarAvisosQuery() : IRequest<List<AvisoExternoEntity>>;

public class ListarAvisosHandler : IRequestHandler<ListarAvisosQuery, List<AvisoExternoEntity>>
{
    private readonly IRepositoryWrite _write;
    public ListarAvisosHandler(IRepositoryWrite write) => _write = write;

    public Task<List<AvisoExternoEntity>> Handle(ListarAvisosQuery q, CancellationToken ct)
        => _write.AvisosExternos.GetTodos();
}
