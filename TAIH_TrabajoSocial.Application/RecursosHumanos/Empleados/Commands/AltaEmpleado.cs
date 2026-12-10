using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-07: alta de personal. El SP ocupa una plaza libre; sin plaza no hay alta.
public record AltaEmpleadoCommand(
    string Nombre,
    string? Curp,
    string? Contacto,
    Guid Puesto,
    Guid Area,
    string? TipoContrato,
    DateTime FechaIngreso,
    string? Especialidad = null,
    string? CedulaProfesional = null) : IRequest<RespuestaEntity?>;

public class AltaEmpleadoHandler : IRequestHandler<AltaEmpleadoCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public AltaEmpleadoHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(AltaEmpleadoCommand c, CancellationToken ct)
    {
        var empleado = c with { Curp = c.Curp?.Trim().ToUpperInvariant() };
        if (!empleado.Nombre.TieneTexto()) return Respuestas.Invalida(MensajesValidacion.NombreRequerido);
        if (!empleado.Curp.EsCurpValida()) return Respuestas.Invalida(MensajesValidacion.CurpInvalida);
        return _write.Empleados.Alta(empleado);
    }
}
