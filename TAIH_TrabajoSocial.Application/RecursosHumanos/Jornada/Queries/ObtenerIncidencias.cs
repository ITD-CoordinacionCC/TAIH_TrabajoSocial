using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-06: incidencias por empleado y/o estado (ej. las PorAutorizar del jefe).
public record ObtenerIncidenciasQuery(Guid? Empleado, string? Estado) : IRequest<List<IncidenciaEntity>>;

public class ObtenerIncidenciasHandler : IRequestHandler<ObtenerIncidenciasQuery, List<IncidenciaEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerIncidenciasHandler(IRepositoryRead read) => _read = read;

    public Task<List<IncidenciaEntity>> Handle(ObtenerIncidenciasQuery q, CancellationToken ct)
    {
        var estado = q.Estado.TryEnum(out EstadoIncidencia valor) ? valor.ToString() : null;
        return _read.Jornada.GetIncidencias(q.Empleado, estado);
    }
}
