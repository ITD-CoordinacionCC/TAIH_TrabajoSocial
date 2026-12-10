using Microsoft.Extensions.Configuration;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Infraestructura.BD.Context;

namespace TAIH_TrabajoSocial.Infraestructura;

// Resuelve TODO contra la RÉPLICA (cadena "Replica").
public class RepositoryRead : IRepositoryRead
{
    private readonly DatabaseConfig _db;
    public RepositoryRead(IConfiguration configuration)
        => _db = new DatabaseConfig(configuration.GetConnectionString("Replica"));

    public IPacientes Pacientes => new Pacientes(_db);
    public IDerechohabiencia Derechohabiencia => new Derechohabiencia(_db);
    public ISolicitudes Solicitudes => new Solicitudes(_db);
    public ICasos Casos => new Casos(_db);
    public IEgreso Egreso => new Egreso(_db);
    public IPersonal Personal => new Personal(_db);
}
