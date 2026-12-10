using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-44 — Consultar estado del egreso social de un paciente (lectura -> réplica).
public record ObtenerEstadoEgresoQuery(int IdPaciente) : IRequest<EgresoEstadoEntity?>;

public class ObtenerEstadoEgresoHandler : IRequestHandler<ObtenerEstadoEgresoQuery, EgresoEstadoEntity?>
{
    private readonly IRepositoryRead _read;
    public ObtenerEstadoEgresoHandler(IRepositoryRead read) => _read = read;

    public Task<EgresoEstadoEntity?> Handle(ObtenerEstadoEgresoQuery request, CancellationToken ct)
        => _read.Egreso.GetEstadoPorPaciente(request.IdPaciente);
}
