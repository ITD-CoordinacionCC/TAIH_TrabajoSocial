using Dapper;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.BD.Context;

public class Eventos : IEventosLectura, IEventosEscritura
{
    private readonly DatabaseConfig _db;
    public Eventos(DatabaseConfig db) => _db = db;

    public Task<List<EventoRecibidoEntity>> Get(string? tipo, bool? procesado)
    {
        var p = new DynamicParameters();
        p.Add("@tipo", tipo);
        p.Add("@procesado", procesado);
        return _db.GetData<EventoRecibidoEntity>(StoredProcedures.GetEventosRecibidos, p);
    }

    public Task<RespuestaEntity?> Recibir(RecibirEventoCommand evento)
    {
        var p = new DynamicParameters();
        p.Add("@id_paciente", evento.IdPaciente);
        p.Add("@tipo", evento.Tipo);
        p.Add("@modulo_origen", evento.ModuloOrigen);
        return _db.GetSingleData<RespuestaEntity>(StoredProcedures.PostEventoRecibido, p);
    }

    public Task<RespuestaEntity?> MarcarAtendido(Guid uuid)
    {
        var p = new DynamicParameters();
        p.Add("@uuid", uuid);
        return _db.GetSingleData<RespuestaEntity>(StoredProcedures.PatchEventoRecibido, p);
    }
}
