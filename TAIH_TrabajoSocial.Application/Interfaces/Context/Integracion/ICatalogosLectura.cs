using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-46: catálogos operativos de Trabajo Social.
public interface ICatalogosLectura
{
    Task<List<CatalogoEntity>> GetPrioridades();
    Task<List<CatalogoEntity>> GetNiveles();
}
