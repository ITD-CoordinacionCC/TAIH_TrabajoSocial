using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Consumo hacia Almacén: equipo médico para el egreso (CU-18/CU-19).
// TS solo CREA la solicitud y CONSULTA su seguimiento; Almacén autoriza/entrega/devuelve.
public interface IAlmacenClient
{
    Task<SeguimientoEquipoDto?> SolicitarEquipo(SolicitudEquipoRequest req);
    Task<SeguimientoEquipoDto?> ConsultarEquipo(string folioSolicitud);
}
