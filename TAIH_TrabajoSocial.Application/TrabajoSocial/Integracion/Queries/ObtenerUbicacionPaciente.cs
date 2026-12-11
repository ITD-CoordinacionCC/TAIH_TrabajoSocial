using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-03/CU-06 — consultar la ubicación del paciente a Piso (servicio/habitación/cama).
public record ObtenerUbicacionPacienteQuery(Guid PacienteUuid) : IRequest<List<HospitalizacionDto>>;

public class ObtenerUbicacionPacienteHandler
    : IRequestHandler<ObtenerUbicacionPacienteQuery, List<HospitalizacionDto>>
{
    private readonly IPisoClient _piso;
    public ObtenerUbicacionPacienteHandler(IPisoClient piso) => _piso = piso;

    public Task<List<HospitalizacionDto>> Handle(ObtenerUbicacionPacienteQuery q, CancellationToken ct)
        => _piso.ObtenerUbicacion(q.PacienteUuid);
}
