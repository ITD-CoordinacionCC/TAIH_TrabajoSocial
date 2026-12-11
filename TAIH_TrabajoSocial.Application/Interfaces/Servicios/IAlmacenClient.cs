using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Consumo hacia Almacén: equipo médico para el egreso (CU-18/CU-19). Provisional.
public interface IAlmacenClient
{
    Task<SolicitudEquipoCreadaDto?> SolicitarEquipo(SolicitudEquipoRequest req);
    Task<EstadoEquipoDto?> ConsultarEquipo(string folio);
}
