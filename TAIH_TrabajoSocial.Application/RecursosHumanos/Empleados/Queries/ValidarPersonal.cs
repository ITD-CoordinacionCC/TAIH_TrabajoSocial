using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-12: validar que un usuario es personal activo (y del área, si se indica).
// Si el empleado no existe se responde "no autorizado", nunca un error.
public record ValidarPersonalQuery(Guid Empleado, Guid? Area) : IRequest<ValidacionPersonalEntity>;

public class ValidarPersonalHandler : IRequestHandler<ValidarPersonalQuery, ValidacionPersonalEntity>
{
    private readonly IRepositoryRead _read;
    public ValidarPersonalHandler(IRepositoryRead read) => _read = read;

    public async Task<ValidacionPersonalEntity> Handle(ValidarPersonalQuery q, CancellationToken ct)
        => await _read.Empleados.Validar(q.Empleado, q.Area)
           ?? new ValidacionPersonalEntity { Uuid = q.Empleado };
}
