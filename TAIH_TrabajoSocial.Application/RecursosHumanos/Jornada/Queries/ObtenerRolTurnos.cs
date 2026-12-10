using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-05: rol de turnos y guardias publicado para un periodo.
public record ObtenerRolTurnosQuery(
    Guid? Area,
    Guid? Empleado,
    DateTime FechaInicio,
    DateTime FechaFin) : IRequest<List<AsignacionTurnoEntity>>;

public class ObtenerRolTurnosHandler : IRequestHandler<ObtenerRolTurnosQuery, List<AsignacionTurnoEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerRolTurnosHandler(IRepositoryRead read) => _read = read;

    public Task<List<AsignacionTurnoEntity>> Handle(ObtenerRolTurnosQuery q, CancellationToken ct)
        => q.FechaInicio.RangoValido(q.FechaFin)
            ? _read.Jornada.GetRolTurnos(q)
            : Task.FromResult(new List<AsignacionTurnoEntity>());
}
