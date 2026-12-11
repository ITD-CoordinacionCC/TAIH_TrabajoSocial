using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Avisos que nos mandan otros módulos (Urgencias, Piso...). Escribe en la PRIMARIA.
public interface IAvisosExternos
{
    Task<AvisoExternoResultadoEntity?> Registrar(AvisoExternoRequest req);
    Task<List<AvisoExternoEntity>> GetTodos();   // bandeja
}
