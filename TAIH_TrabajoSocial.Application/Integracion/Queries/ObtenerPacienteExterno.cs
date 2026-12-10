using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Consulta Externa ENV-001 — paciente + vigencia por curp.
public record ObtenerPacienteExternoPorCurpQuery(string Curp) : IRequest<PacienteExternoVigenciaDto?>;

public class ObtenerPacienteExternoPorCurpHandler
    : IRequestHandler<ObtenerPacienteExternoPorCurpQuery, PacienteExternoVigenciaDto?>
{
    private readonly IRepositoryRead _read;
    public ObtenerPacienteExternoPorCurpHandler(IRepositoryRead read) => _read = read;
    public Task<PacienteExternoVigenciaDto?> Handle(ObtenerPacienteExternoPorCurpQuery q, CancellationToken ct)
        => _read.Externa.GetPacientePorCurp(q.Curp);
}

// Consulta Externa ENV-001 — paciente + vigencia por clave (uuid).
public record ObtenerPacienteExternoPorClaveQuery(Guid Clave) : IRequest<PacienteExternoVigenciaDto?>;

public class ObtenerPacienteExternoPorClaveHandler
    : IRequestHandler<ObtenerPacienteExternoPorClaveQuery, PacienteExternoVigenciaDto?>
{
    private readonly IRepositoryRead _read;
    public ObtenerPacienteExternoPorClaveHandler(IRepositoryRead read) => _read = read;
    public Task<PacienteExternoVigenciaDto?> Handle(ObtenerPacienteExternoPorClaveQuery q, CancellationToken ct)
        => _read.Externa.GetPacientePorClave(q.Clave);
}
