using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-04: asistencia por empleado, área y periodo (con horas trabajadas y retardos).
public record ObtenerAsistenciaQuery(
    Guid? Empleado,
    Guid? Area,
    DateTime FechaInicio,
    DateTime FechaFin) : IRequest<List<AsistenciaEntity>>;

public class ObtenerAsistenciaHandler : IRequestHandler<ObtenerAsistenciaQuery, List<AsistenciaEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerAsistenciaHandler(IRepositoryRead read) => _read = read;

    public Task<List<AsistenciaEntity>> Handle(ObtenerAsistenciaQuery q, CancellationToken ct)
        => q.FechaInicio.RangoValido(q.FechaFin)
            ? _read.Jornada.GetAsistencia(q)
            : Task.FromResult(new List<AsistenciaEntity>());
}
