using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-33 — Consultar información clínica relevante (la expone Expediente Clínico).
public record ObtenerInfoClinicaQuery(int IdPaciente) : IRequest<InfoClinicaDto?>;

public class ObtenerInfoClinicaHandler : IRequestHandler<ObtenerInfoClinicaQuery, InfoClinicaDto?>
{
    private readonly IIntegracionExterna _ext;
    public ObtenerInfoClinicaHandler(IIntegracionExterna ext) => _ext = ext;

    public Task<InfoClinicaDto?> Handle(ObtenerInfoClinicaQuery request, CancellationToken ct)
        => _ext.ObtenerInfoClinica(request.IdPaciente);
}
