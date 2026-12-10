using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-11: datos de un empleado (nombre, puesto, área, rol, estado). Null = "no encontrado".
public record ObtenerEmpleadoQuery(Guid Uuid) : IRequest<EmpleadoEntity?>;

public class ObtenerEmpleadoHandler : IRequestHandler<ObtenerEmpleadoQuery, EmpleadoEntity?>
{
    private readonly IRepositoryRead _read;
    public ObtenerEmpleadoHandler(IRepositoryRead read) => _read = read;

    public Task<EmpleadoEntity?> Handle(ObtenerEmpleadoQuery q, CancellationToken ct)
        => _read.Empleados.GetPorUuid(q.Uuid);
}
