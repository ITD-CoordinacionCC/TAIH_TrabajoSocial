using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-35 — consultar las citas del paciente (las expone Consulta Externa).
// Consumo REAL vía IConsultaExternaClient (antes era stub simulado).
public record ObtenerCitasQuery(Guid PacienteUuid) : IRequest<List<CitaDto>>;

public class ObtenerCitasHandler : IRequestHandler<ObtenerCitasQuery, List<CitaDto>>
{
    private readonly IConsultaExternaClient _ce;
    public ObtenerCitasHandler(IConsultaExternaClient ce) => _ce = ce;

    public Task<List<CitaDto>> Handle(ObtenerCitasQuery request, CancellationToken ct)
        => _ce.ObtenerCitas(request.PacienteUuid);
}
