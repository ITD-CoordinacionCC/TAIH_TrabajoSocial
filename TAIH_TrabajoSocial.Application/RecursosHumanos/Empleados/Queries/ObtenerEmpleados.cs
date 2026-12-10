using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-01: buscar empleados por área y/o estado.
public record ObtenerEmpleadosQuery(Guid? Area, string? Estado) : IRequest<List<EmpleadoEntity>>;

public class ObtenerEmpleadosHandler : IRequestHandler<ObtenerEmpleadosQuery, List<EmpleadoEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerEmpleadosHandler(IRepositoryRead read) => _read = read;

    public Task<List<EmpleadoEntity>> Handle(ObtenerEmpleadosQuery q, CancellationToken ct)
    {
        var estado = q.Estado.TryEnum(out EstadoEmpleado valor) ? valor.ToString() : null;
        return _read.Empleados.Get(q.Area, estado);
    }
}
