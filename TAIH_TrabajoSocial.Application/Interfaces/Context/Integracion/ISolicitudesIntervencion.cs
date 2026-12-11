using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Solicitudes de intervención que nos mandan otros módulos (Piso, Urgencias...).
// Escribe y lee en la PRIMARIA: la tabla es nuestra y no está en la replicación,
// y además necesitamos leer lo recién escrito (read-after-write) para el estado.
public interface ISolicitudesIntervencion
{
    Task<SolicitudIntervencionResultadoEntity?> Registrar(SolicitudIntervencionRequest req);
    Task<SolicitudIntervencionEntity?> GetPorFolio(string folio);
    Task<List<SolicitudIntervencionEntity>> GetTodas(string? estado);   // bandeja
    Task<SolicitudIntervencionResultadoEntity?> ActualizarEstado(string folio, ActualizarEstadoSolicitudRequest req);  // #3
}
