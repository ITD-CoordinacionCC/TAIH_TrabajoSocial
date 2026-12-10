using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-14 — Consultar historial del caso (lectura -> réplica).
public record ObtenerHistorialCasoQuery(Guid Caso) : IRequest<List<HistorialEventoEntity>>;

public class ObtenerHistorialCasoHandler : IRequestHandler<ObtenerHistorialCasoQuery, List<HistorialEventoEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerHistorialCasoHandler(IRepositoryRead read) => _read = read;

    public Task<List<HistorialEventoEntity>> Handle(ObtenerHistorialCasoQuery request, CancellationToken ct)
        => _read.Casos.GetHistorial(request.Caso);
}
