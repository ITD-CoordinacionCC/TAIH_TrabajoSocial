using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-45: trabajadores sociales con su turno y guardia del día (por defecto, hoy).
public record ObtenerTrabajadoresSocialesQuery(DateTime? Fecha) : IRequest<List<TrabajadorSocialEntity>>;

public class ObtenerTrabajadoresSocialesHandler : IRequestHandler<ObtenerTrabajadoresSocialesQuery, List<TrabajadorSocialEntity>>
{
    private readonly IRepositoryRead _read;
    public ObtenerTrabajadoresSocialesHandler(IRepositoryRead read) => _read = read;

    public Task<List<TrabajadorSocialEntity>> Handle(ObtenerTrabajadoresSocialesQuery q, CancellationToken ct)
        => _read.Empleados.GetTrabajadoresSociales(q.Fecha ?? DateTime.Today);
}
