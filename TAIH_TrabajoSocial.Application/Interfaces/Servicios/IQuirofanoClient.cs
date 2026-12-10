using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Cliente hacia Quirófano (http://localhost:5107).
public interface IQuirofanoClient
{
    Task<List<CirugiaDto>> ObtenerCirugias(string fecha);                      // CU-36  (fecha yyyy-MM-dd)
}
