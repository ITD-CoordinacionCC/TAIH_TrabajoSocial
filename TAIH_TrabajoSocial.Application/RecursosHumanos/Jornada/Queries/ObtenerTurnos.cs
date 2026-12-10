using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-05: catálogo de turnos definidos.
public record ObtenerTurnosQuery : IRequest<List<TurnoEntity>>;

public class ObtenerTurnosHandler : IRequestHandler<ObtenerTurnosQuery, List<TurnoEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerTurnosHandler(IRepositoryRead read) => _read = read;

    public Task<List<TurnoEntity>> Handle(ObtenerTurnosQuery q, CancellationToken ct)
        => _read.Jornada.GetTurnos();
}
