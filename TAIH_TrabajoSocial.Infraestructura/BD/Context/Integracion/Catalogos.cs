using Dapper;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.BD.Context;

public class Catalogos : ICatalogosLectura, ICatalogosEscritura
{
    private readonly DatabaseConfig _db;
    public Catalogos(DatabaseConfig db) => _db = db;

    public Task<List<CatalogoEntity>> GetPrioridades()
        => _db.GetData<CatalogoEntity>(StoredProcedures.GetPrioridades);

    public Task<List<CatalogoEntity>> GetNiveles()
        => _db.GetData<CatalogoEntity>(StoredProcedures.GetNiveles);

    public Task<RespuestaEntity?> RegistrarPrioridad(CatalogoCommand prioridad)
        => Guardar(StoredProcedures.PostPrioridad, prioridad);

    public Task<RespuestaEntity?> ActualizarPrioridad(CatalogoCommand prioridad)
        => Guardar(StoredProcedures.PatchPrioridad, prioridad);

    public Task<RespuestaEntity?> RegistrarNivel(CatalogoCommand nivel)
        => Guardar(StoredProcedures.PostNivel, nivel);

    public Task<RespuestaEntity?> ActualizarNivel(CatalogoCommand nivel)
        => Guardar(StoredProcedures.PatchNivel, nivel);

    // Los cuatro SP comparten la misma firma (@nombre, @descripcion).
    private Task<RespuestaEntity?> Guardar(string storedProcedure, CatalogoCommand catalogo)
    {
        var p = new DynamicParameters();
        p.Add("@nombre", catalogo.Nombre);
        p.Add("@descripcion", catalogo.Descripcion);
        return _db.GetSingleData<RespuestaEntity>(storedProcedure, p);
    }
}
