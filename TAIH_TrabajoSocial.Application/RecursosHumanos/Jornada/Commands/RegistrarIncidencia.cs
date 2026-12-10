using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-06: registrar falta, permiso, vacaciones o incapacidad.
// Permiso y Vacaciones quedan PorAutorizar hasta que el jefe de área resuelve.
public record RegistrarIncidenciaCommand(
    Guid Empleado,
    string Tipo,
    DateTime FechaInicio,
    DateTime FechaFin,
    string? Motivo,
    string? Documento) : IRequest<RespuestaEntity?>;

public class RegistrarIncidenciaHandler : IRequestHandler<RegistrarIncidenciaCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public RegistrarIncidenciaHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(RegistrarIncidenciaCommand c, CancellationToken ct)
    {
        if (!c.Tipo.TryEnum(out TipoIncidencia tipo))
            return Respuestas.Invalida(MensajesValidacion.TipoIncidenciaInvalido);
        if (!c.FechaInicio.RangoValido(c.FechaFin))
            return Respuestas.Invalida(MensajesValidacion.RangoFechasInvalido);
        return _write.Jornada.RegistrarIncidencia(c with { Tipo = tipo.ToString() });
    }
}
