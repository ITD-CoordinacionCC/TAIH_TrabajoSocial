using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public interface IEventosEscritura
{
    Task<RespuestaEntity?> Recibir(RecibirEventoCommand evento);
    Task<RespuestaEntity?> MarcarAtendido(Guid uuid);
}
