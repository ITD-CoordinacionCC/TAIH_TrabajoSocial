using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-36 — Recibir/consultar la programación quirúrgica (la expone Quirófano).
public record ObtenerProgramacionQuirurgicaQuery(int IdPaciente) : IRequest<ProgramacionQuirurgicaDto?>;

public class ObtenerProgramacionQuirurgicaHandler
    : IRequestHandler<ObtenerProgramacionQuirurgicaQuery, ProgramacionQuirurgicaDto?>
{
    private readonly IIntegracionExterna _ext;
    public ObtenerProgramacionQuirurgicaHandler(IIntegracionExterna ext) => _ext = ext;

    public Task<ProgramacionQuirurgicaDto?> Handle(ObtenerProgramacionQuirurgicaQuery request, CancellationToken ct)
        => _ext.ObtenerProgramacionQuirurgica(request.IdPaciente);
}
