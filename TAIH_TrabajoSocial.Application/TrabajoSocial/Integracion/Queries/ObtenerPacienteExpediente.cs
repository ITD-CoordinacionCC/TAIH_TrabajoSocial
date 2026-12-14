using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-32 — ficha del paciente desde Expediente Clínico (consumo REAL, EXP-2 GET /api/pacientes/{uuid}).
// null = no existe en Expediente o Expediente no respondió.
public record ObtenerPacienteExpedienteQuery(Guid PacienteUuid) : IRequest<ExpedientePacienteDto?>;

public class ObtenerPacienteExpedienteHandler
    : IRequestHandler<ObtenerPacienteExpedienteQuery, ExpedientePacienteDto?>
{
    private readonly IExpedienteClient _expediente;
    public ObtenerPacienteExpedienteHandler(IExpedienteClient expediente) => _expediente = expediente;

    public Task<ExpedientePacienteDto?> Handle(ObtenerPacienteExpedienteQuery q, CancellationToken ct)
        => _expediente.ObtenerPaciente(q.PacienteUuid);
}
