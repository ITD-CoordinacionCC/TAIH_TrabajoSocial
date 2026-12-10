using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-37 a CU-40: bandeja de avisos recibidos de otros módulos.
public interface IEventosLectura
{
    Task<List<EventoRecibidoEntity>> Get(string? tipo, bool? procesado);
}
