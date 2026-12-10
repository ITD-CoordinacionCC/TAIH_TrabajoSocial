using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// QX-05: Quirófano valida a una persona del personal (puesto, especialidad, cédula, turno).
public record ObtenerPersonalQuery(Guid PersonalUuid) : IRequest<PersonalEntity?>;

public class ObtenerPersonalHandler : IRequestHandler<ObtenerPersonalQuery, PersonalEntity?>
{
    private readonly IRepositoryRead _read;
    public ObtenerPersonalHandler(IRepositoryRead read) => _read = read;

    public Task<PersonalEntity?> Handle(ObtenerPersonalQuery q, CancellationToken ct)
        => _read.Empleados.GetPersonal(q.PersonalUuid);
}
