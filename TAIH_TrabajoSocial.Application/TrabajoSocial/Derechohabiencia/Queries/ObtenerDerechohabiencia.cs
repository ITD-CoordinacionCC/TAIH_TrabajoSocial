using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public record ObtenerDerechohabienciaQuery(int IdPaciente) : IRequest<List<DerechohabienciaEntity>>;

public class ObtenerDerechohabienciaHandler : IRequestHandler<ObtenerDerechohabienciaQuery, List<DerechohabienciaEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerDerechohabienciaHandler(IRepositoryRead read) => _read = read;

    public Task<List<DerechohabienciaEntity>> Handle(ObtenerDerechohabienciaQuery request, CancellationToken ct)
        => _read.Derechohabiencia.Get(request.IdPaciente);
}
