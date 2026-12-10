using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-04: registrar entrada o salida. La entrada tarde (más allá de la tolerancia) queda como Retardo.
public record RegistrarAsistenciaCommand(
    Guid Empleado,
    DateTime Fecha,
    TimeSpan Hora,
    string Tipo) : IRequest<RespuestaEntity?>;

public class RegistrarAsistenciaHandler : IRequestHandler<RegistrarAsistenciaCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public RegistrarAsistenciaHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(RegistrarAsistenciaCommand c, CancellationToken ct)
    {
        if (!c.Tipo.TryEnum(out TipoRegistroAsistencia tipo))
            return Respuestas.Invalida(MensajesValidacion.TipoAsistenciaInvalido);
        return _write.Jornada.RegistrarAsistencia(c with { Tipo = tipo.ToString() });
    }
}
