using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-41: estatus social del paciente para otros módulos.
// - Sin caso abierto: TieneRegistro = false (no es error).
// - Caso médico-legal: solo se expone la bandera, nunca el detalle (RN-09).
public record ObtenerEstatusSocialQuery(int IdPaciente) : IRequest<EstatusSocialEntity>;

public class ObtenerEstatusSocialHandler : IRequestHandler<ObtenerEstatusSocialQuery, EstatusSocialEntity>
{
    private readonly IRepositoryRead _read;
    public ObtenerEstatusSocialHandler(IRepositoryRead read) => _read = read;

    public async Task<EstatusSocialEntity> Handle(ObtenerEstatusSocialQuery q, CancellationToken ct)
    {
        var estatus = await _read.EstatusSocial.Get(q.IdPaciente);
        if (estatus is null) return new EstatusSocialEntity();
        return estatus.EsMedicoLegal
            ? new EstatusSocialEntity { Caso = estatus.Caso, EstadoCaso = estatus.EstadoCaso, EsMedicoLegal = true }
            : estatus;
    }
}
