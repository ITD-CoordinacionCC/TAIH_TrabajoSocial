using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Servicio EXPUESTO (contrato Farmacia/Almacén): derechohabiencia por UUID de paciente.
public record ObtenerDerechohabienciaExternaQuery(Guid PacienteId) : IRequest<DerechohabienciaExternaDto?>;

public class ObtenerDerechohabienciaExternaHandler
    : IRequestHandler<ObtenerDerechohabienciaExternaQuery, DerechohabienciaExternaDto?>
{
    private readonly IRepositoryRead _read;
    public ObtenerDerechohabienciaExternaHandler(IRepositoryRead read) => _read = read;

    public Task<DerechohabienciaExternaDto?> Handle(ObtenerDerechohabienciaExternaQuery request, CancellationToken ct)
        => _read.Derechohabiencia.GetExternaPorUuid(request.PacienteId);
}
