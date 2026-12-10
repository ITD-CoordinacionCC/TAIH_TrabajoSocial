using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-09: cambio de puesto y/o área con fecha de vigencia. Sin plaza libre no se guarda.
public record RegistrarMovimientoCommand(
    Guid Empleado,
    Guid? Puesto,
    Guid? Area,
    DateTime FechaVigencia,
    string? Motivo) : IRequest<RespuestaEntity?>;

public class RegistrarMovimientoHandler : IRequestHandler<RegistrarMovimientoCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public RegistrarMovimientoHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(RegistrarMovimientoCommand c, CancellationToken ct)
    {
        if (!c.Puesto.HasValue && !c.Area.HasValue) return Respuestas.Invalida(MensajesValidacion.SinCambios);
        return _write.Empleados.RegistrarMovimiento(c);
    }
}
