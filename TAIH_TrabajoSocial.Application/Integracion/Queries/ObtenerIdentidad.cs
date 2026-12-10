using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// QX-06 — identidad del paciente (servicio expuesto a Quirófano).
public record ObtenerIdentidadQuery(Guid PacienteUuid) : IRequest<IdentidadConsentimientoDto?>;

public class ObtenerIdentidadHandler : IRequestHandler<ObtenerIdentidadQuery, IdentidadConsentimientoDto?>
{
    private readonly IRepositoryRead _read;
    public ObtenerIdentidadHandler(IRepositoryRead read) => _read = read;
    public Task<IdentidadConsentimientoDto?> Handle(ObtenerIdentidadQuery q, CancellationToken ct)
        => _read.Externa.GetIdentidad(q.PacienteUuid);
}
