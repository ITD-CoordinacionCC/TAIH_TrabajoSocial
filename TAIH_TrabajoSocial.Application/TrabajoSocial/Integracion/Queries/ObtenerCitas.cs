using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-35 — Recibir/consultar las citas del paciente (las expone Consulta Externa).
public record ObtenerCitasQuery(int IdPaciente) : IRequest<List<CitaDto>>;

public class ObtenerCitasHandler : IRequestHandler<ObtenerCitasQuery, List<CitaDto>>
{
    private readonly IIntegracionExterna _ext;
    public ObtenerCitasHandler(IIntegracionExterna ext) => _ext = ext;

    public Task<List<CitaDto>> Handle(ObtenerCitasQuery request, CancellationToken ct)
        => _ext.ObtenerCitas(request.IdPaciente);
}
