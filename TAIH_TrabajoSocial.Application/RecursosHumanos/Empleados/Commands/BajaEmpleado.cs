using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-08: baja de personal. Libera la plaza; si tiene turnos futuros avisa (409)
// salvo que se confirme con Forzar = true.
public record BajaEmpleadoCommand(
    Guid Uuid,
    string? Motivo,
    DateTime? FechaBaja,
    bool Forzar = false) : IRequest<RespuestaEntity?>;

public class BajaEmpleadoHandler : IRequestHandler<BajaEmpleadoCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public BajaEmpleadoHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(BajaEmpleadoCommand c, CancellationToken ct)
        => _write.Empleados.Baja(c);
}
