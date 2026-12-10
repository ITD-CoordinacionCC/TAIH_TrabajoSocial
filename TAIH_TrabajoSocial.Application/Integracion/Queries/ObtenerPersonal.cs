using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// QX-05 — Validar una persona del personal (servicio expuesto a Quirófano).
public record ObtenerPersonalQuery(Guid PersonalUuid) : IRequest<PersonalDto?>;

public class ObtenerPersonalHandler : IRequestHandler<ObtenerPersonalQuery, PersonalDto?>
{
    private readonly IRepositoryRead _read;
    public ObtenerPersonalHandler(IRepositoryRead read) => _read = read;

    public Task<PersonalDto?> Handle(ObtenerPersonalQuery request, CancellationToken ct)
        => _read.Personal.GetPorUuid(request.PersonalUuid);
}
