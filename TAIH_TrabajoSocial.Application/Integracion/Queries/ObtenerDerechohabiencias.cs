using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Expediente — derechohabiencias por curp o número de afiliación (lista).
public record ObtenerDerechohabienciasQuery(string? Curp, string? NumeroAfiliacion)
    : IRequest<List<DerechohabienciaVigenciaDto>>;

public class ObtenerDerechohabienciasHandler
    : IRequestHandler<ObtenerDerechohabienciasQuery, List<DerechohabienciaVigenciaDto>>
{
    private readonly IRepositoryRead _read;
    public ObtenerDerechohabienciasHandler(IRepositoryRead read) => _read = read;
    public Task<List<DerechohabienciaVigenciaDto>> Handle(ObtenerDerechohabienciasQuery q, CancellationToken ct)
        => _read.Externa.GetDerechohabiencias(q.Curp, q.NumeroAfiliacion);
}
