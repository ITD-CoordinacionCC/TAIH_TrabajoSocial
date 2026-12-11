using Dapper;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.BD.Context;

// Intake de solicitudes de intervención (Piso/Urgencias). Primaria.
public class SolicitudesIntervencion : ISolicitudesIntervencion
{
    private readonly DatabaseConfig _db;
    public SolicitudesIntervencion(DatabaseConfig db) => _db = db;

    public Task<SolicitudIntervencionResultadoEntity?> Registrar(SolicitudIntervencionRequest req)
    {
        var p = new DynamicParameters();
        p.Add("@modulo_origen", req.ModuloOrigen);
        p.Add("@folio_referencia", req.FolioReferencia);
        p.Add("@paciente_uuid", req.PacienteUuid);
        p.Add("@solicitante_uuid", req.SolicitanteUuid);
        p.Add("@tipo_intervencion", req.TipoIntervencion);
        p.Add("@motivo", req.Motivo);
        p.Add("@prioridad", req.Prioridad);
        p.Add("@habitacion", req.Habitacion);
        p.Add("@cama", req.Cama);
        return _db.GetSingleData<SolicitudIntervencionResultadoEntity>(
            StoredProcedures.PostSolicitudIntervencion, p);
    }

    public Task<SolicitudIntervencionEntity?> GetPorFolio(string folio)
    {
        var p = new DynamicParameters();
        p.Add("@folio", folio);
        return _db.GetSingleData<SolicitudIntervencionEntity>(
            StoredProcedures.GetSolicitudIntervencionPorFolio, p);
    }

    public Task<List<SolicitudIntervencionEntity>> GetTodas(string? estado)
    {
        var p = new DynamicParameters();
        p.Add("@estado", string.IsNullOrWhiteSpace(estado) ? null : estado);
        return _db.GetData<SolicitudIntervencionEntity>(StoredProcedures.GetSolicitudesIntervencion, p);
    }

    public Task<SolicitudIntervencionResultadoEntity?> ActualizarEstado(string folio, ActualizarEstadoSolicitudRequest req)
    {
        var p = new DynamicParameters();
        p.Add("@folio", folio);
        p.Add("@estado", req.Estado);
        p.Add("@trabajador_social_uuid", req.TrabajadorSocialUuid);
        p.Add("@observaciones", req.Observaciones);
        return _db.GetSingleData<SolicitudIntervencionResultadoEntity>(
            StoredProcedures.PatchSolicitudIntervencionEstado, p);
    }
}
