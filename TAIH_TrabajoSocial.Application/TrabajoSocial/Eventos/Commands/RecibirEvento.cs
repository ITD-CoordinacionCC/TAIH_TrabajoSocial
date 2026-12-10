using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-37 a CU-40: un solo punto de entrada para los avisos de otros módulos
// (alta programada, defunción, alta voluntaria, abandono, inasistencia).
// CU-38: una defunción sin caso abierto abre uno automáticamente (lo hace el SP).
public record RecibirEventoCommand(
    int IdPaciente,
    string Tipo,
    string ModuloOrigen) : IRequest<RespuestaEntity?>;

public class RecibirEventoHandler : IRequestHandler<RecibirEventoCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public RecibirEventoHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(RecibirEventoCommand c, CancellationToken ct)
    {
        if (c.IdPaciente <= 0) return Respuestas.Invalida(MensajesValidacion.PacienteInvalido);
        if (!c.ModuloOrigen.TieneTexto()) return Respuestas.Invalida(MensajesValidacion.ModuloRequerido);
        if (!c.Tipo.TryEnum(out TipoEventoRecibido tipo)) return Respuestas.Invalida(MensajesValidacion.TipoEventoInvalido);
        return _write.Eventos.Recibir(c with { Tipo = tipo.ToString().ACamelCase() });
    }
}
