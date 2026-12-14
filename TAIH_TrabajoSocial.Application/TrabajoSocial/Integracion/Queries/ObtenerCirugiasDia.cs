using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-36 — programa quirúrgico del día desde Quirófano (consumo REAL, QX-19.1
// GET /api/externa/v1/cirugias?fecha=yyyy-MM-dd). Si llega pacienteUuid se filtra a ese paciente.
public record ObtenerCirugiasDiaQuery(DateOnly Fecha, Guid? PacienteUuid) : IRequest<List<CirugiaDto>>;

public class ObtenerCirugiasDiaHandler : IRequestHandler<ObtenerCirugiasDiaQuery, List<CirugiaDto>>
{
    private readonly IQuirofanoClient _quirofano;
    public ObtenerCirugiasDiaHandler(IQuirofanoClient quirofano) => _quirofano = quirofano;

    public async Task<List<CirugiaDto>> Handle(ObtenerCirugiasDiaQuery q, CancellationToken ct)
    {
        var cirugias = await _quirofano.ObtenerCirugias(q.Fecha.ToString("yyyy-MM-dd"));
        return q.PacienteUuid is { } paciente
            ? cirugias.Where(c => c.PacienteUuid == paciente).ToList()
            : cirugias;
    }
}
