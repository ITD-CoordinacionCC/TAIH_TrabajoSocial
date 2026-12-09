using Microsoft.Extensions.Configuration;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Infraestructura.BD.Context;

namespace TAIH_TrabajoSocial.Infraestructura;

// Resuelve TODO contra la PRIMARIA (cadena "Primary").
public class RepositoryWrite : IRepositoryWrite
{
    private readonly DatabaseConfig _db;
    public RepositoryWrite(IConfiguration configuration)
        => _db = new DatabaseConfig(configuration.GetConnectionString("Primary"));

    public IDerechohabiencia Derechohabiencia => new Derechohabiencia(_db);
    public ISolicitudes Solicitudes => new Solicitudes(_db);
    public ICasos Casos => new Casos(_db);
    public IValoraciones Valoraciones => new Valoraciones(_db);
    public IEstudios Estudios => new Estudios(_db);
}
