using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-09: historial de movimientos del empleado.
public record ObtenerMovimientosQuery(Guid Empleado) : IRequest<List<MovimientoEntity>>;

public class ObtenerMovimientosHandler : IRequestHandler<ObtenerMovimientosQuery, List<MovimientoEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerMovimientosHandler(IRepositoryRead read) => _read = read;

    public Task<List<MovimientoEntity>> Handle(ObtenerMovimientosQuery q, CancellationToken ct)
        => _read.Empleados.GetMovimientos(q.Empleado);
}
