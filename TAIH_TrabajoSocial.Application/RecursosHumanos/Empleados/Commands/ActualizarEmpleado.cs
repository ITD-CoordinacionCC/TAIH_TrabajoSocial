using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-01: editar el expediente. El cambio de puesto/área se hace con RH-09 (movimientos).
public record ActualizarEmpleadoCommand(
    Guid Uuid,
    string? Nombre,
    string? Curp,
    string? Contacto,
    string? TipoContrato,
    string? Especialidad = null,
    string? CedulaProfesional = null) : IRequest<RespuestaEntity?>;

public class ActualizarEmpleadoHandler : IRequestHandler<ActualizarEmpleadoCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public ActualizarEmpleadoHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(ActualizarEmpleadoCommand c, CancellationToken ct)
    {
        var empleado = c with { Curp = c.Curp?.Trim().ToUpperInvariant() };
        var hayCambios = new[] { empleado.Nombre, empleado.Curp, empleado.Contacto, empleado.TipoContrato, empleado.Especialidad, empleado.CedulaProfesional }
            .Any(valor => valor.TieneTexto());
        if (!hayCambios) return Respuestas.Invalida(MensajesValidacion.SinCambios);
        if (!empleado.Curp.EsCurpValida()) return Respuestas.Invalida(MensajesValidacion.CurpInvalida);
        return _write.Empleados.Actualizar(empleado);
    }
}
