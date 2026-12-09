using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public record ObtenerPacienteQuery(int? IdPaciente) : IRequest<List<PacienteEntity>>;

public class ObtenerPacienteHandler : IRequestHandler<ObtenerPacienteQuery, List<PacienteEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerPacienteHandler(IRepositoryRead read) => _read = read;

    public Task<List<PacienteEntity>> Handle(ObtenerPacienteQuery request, CancellationToken ct)
        => _read.Pacientes.Get(request.IdPaciente);
}
