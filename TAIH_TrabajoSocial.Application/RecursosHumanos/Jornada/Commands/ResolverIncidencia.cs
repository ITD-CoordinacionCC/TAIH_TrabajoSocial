using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-06: el jefe de área autoriza o rechaza una incidencia PorAutorizar.
public record ResolverIncidenciaCommand(Guid Uuid, string Estado) : IRequest<RespuestaEntity?>;

public class ResolverIncidenciaHandler : IRequestHandler<ResolverIncidenciaCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public ResolverIncidenciaHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(ResolverIncidenciaCommand c, CancellationToken ct)
    {
        var esResolucion = c.Estado.TryEnum(out EstadoIncidencia estado) && estado != EstadoIncidencia.PorAutorizar;
        if (!esResolucion) return Respuestas.Invalida(MensajesValidacion.ResolucionIncidenciaInvalida);
        return _write.Jornada.ResolverIncidencia(c.Uuid, estado.ToString());
    }
}
