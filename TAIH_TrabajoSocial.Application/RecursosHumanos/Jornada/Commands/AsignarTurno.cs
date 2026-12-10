using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// RH-05: asignar turno o guardia. El SP evita duplicados y días con incidencia autorizada.
public record AsignarTurnoCommand(
    Guid Empleado,
    string Turno,
    Guid Area,
    DateTime Fecha,
    bool EsGuardia = false) : IRequest<RespuestaEntity?>;

public class AsignarTurnoHandler : IRequestHandler<AsignarTurnoCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public AsignarTurnoHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(AsignarTurnoCommand c, CancellationToken ct)
    {
        if (!c.Turno.TieneTexto()) return Respuestas.Invalida(MensajesValidacion.TurnoRequerido);
        return _write.Jornada.AsignarTurno(c);
    }
}
