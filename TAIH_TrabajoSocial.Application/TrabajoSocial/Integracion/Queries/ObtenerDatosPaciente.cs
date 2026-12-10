using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-32 — Consultar datos del paciente (los expone Expediente Clínico).
public record ObtenerDatosPacienteQuery(int IdPaciente) : IRequest<PacienteExternoDto?>;

public class ObtenerDatosPacienteHandler : IRequestHandler<ObtenerDatosPacienteQuery, PacienteExternoDto?>
{
    private readonly IIntegracionExterna _ext;
    public ObtenerDatosPacienteHandler(IIntegracionExterna ext) => _ext = ext;

    public Task<PacienteExternoDto?> Handle(ObtenerDatosPacienteQuery request, CancellationToken ct)
        => _ext.ObtenerDatosPaciente(request.IdPaciente);
}
