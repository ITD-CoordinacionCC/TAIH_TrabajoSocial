using Dapper;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.BD.Context;

// Intake de avisos externos (Urgencias/Piso...). Primaria.
public class AvisosExternos : IAvisosExternos
{
    private readonly DatabaseConfig _db;
    public AvisosExternos(DatabaseConfig db) => _db = db;

    public Task<AvisoExternoResultadoEntity?> Registrar(AvisoExternoRequest req)
    {
        var p = new DynamicParameters();
        p.Add("@modulo_origen", req.ModuloOrigen);
        p.Add("@clave_origen", req.ClaveOrigen);
        p.Add("@folio_referencia", req.FolioReferencia);
        p.Add("@tipo_aviso", req.TipoAviso);
        p.Add("@paciente_uuid", req.PacienteUuid);
        p.Add("@motivo", req.Motivo);
        p.Add("@descripcion", req.Descripcion);
        p.Add("@personal_uuid", req.PersonalUuid);
        p.Add("@fecha_aviso", req.FechaAviso);
        p.Add("@fecha_defuncion", req.FechaDefuncion);
        p.Add("@requiere_mp", req.RequiereMinisterioPublico);
        return _db.GetSingleData<AvisoExternoResultadoEntity>(StoredProcedures.PostAvisoExterno, p);
    }

    public Task<List<AvisoExternoEntity>> GetTodos()
        => _db.GetData<AvisoExternoEntity>(StoredProcedures.GetAvisosExternos, new DynamicParameters());
}
