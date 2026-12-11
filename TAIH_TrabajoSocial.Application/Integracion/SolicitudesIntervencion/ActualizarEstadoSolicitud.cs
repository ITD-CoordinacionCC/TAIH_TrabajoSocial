using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// #3: Trabajo Social cambia el estado de una solicitud de intervención
// (atender / poner en proceso / rechazar). La tabla vive en la primaria.
public record ActualizarEstadoSolicitudCommand(string Folio, ActualizarEstadoSolicitudRequest Datos)
    : IRequest<SolicitudIntervencionResultadoEntity?>;

public class ActualizarEstadoSolicitudHandler
    : IRequestHandler<ActualizarEstadoSolicitudCommand, SolicitudIntervencionResultadoEntity?>
{
    private static readonly HashSet<string> Estados = new(StringComparer.OrdinalIgnoreCase)
    {
        "PENDIENTE", "EN_PROCESO", "ATENDIDA", "RECHAZADA"
    };

    private readonly IRepositoryWrite _write;
    public ActualizarEstadoSolicitudHandler(IRepositoryWrite write) => _write = write;

    public Task<SolicitudIntervencionResultadoEntity?> Handle(ActualizarEstadoSolicitudCommand c, CancellationToken ct)
    {
        if (string.IsNullOrWhiteSpace(c.Folio))
            return Invalida("El folio es obligatorio");
        if (string.IsNullOrWhiteSpace(c.Datos.Estado) || !Estados.Contains(c.Datos.Estado))
            return Invalida("estado inválido (PENDIENTE/EN_PROCESO/ATENDIDA/RECHAZADA)");

        return _write.SolicitudesIntervencion.ActualizarEstado(c.Folio.Trim(), new ActualizarEstadoSolicitudRequest
        {
            Estado = c.Datos.Estado.Trim().ToUpperInvariant(),
            TrabajadorSocialUuid = c.Datos.TrabajadorSocialUuid,
            Observaciones = c.Datos.Observaciones
        });
    }

    private static Task<SolicitudIntervencionResultadoEntity?> Invalida(string mensaje)
        => Task.FromResult<SolicitudIntervencionResultadoEntity?>(
            new SolicitudIntervencionResultadoEntity { Codigo = "400", Mensaje = mensaje });
}
