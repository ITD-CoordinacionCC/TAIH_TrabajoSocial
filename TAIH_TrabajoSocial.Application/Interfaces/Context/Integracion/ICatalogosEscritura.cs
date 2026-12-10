using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public interface ICatalogosEscritura
{
    Task<RespuestaEntity?> RegistrarPrioridad(CatalogoCommand prioridad);
    Task<RespuestaEntity?> ActualizarPrioridad(CatalogoCommand prioridad);
    Task<RespuestaEntity?> RegistrarNivel(CatalogoCommand nivel);
    Task<RespuestaEntity?> ActualizarNivel(CatalogoCommand nivel);
}
