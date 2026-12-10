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
    public IExterna Externa => new Externa(_db);

    // Recursos Humanos e Integración (Persona 3)
    public IEmpleadosLectura Empleados => new Empleados(_db);
    public IOrganizacionLectura Organizacion => new Organizacion(_db);
    public IJornadaLectura Jornada => new Jornada(_db);
    public IEventosLectura Eventos => new Eventos(_db);
    public IEstatusSocial EstatusSocial => new EstatusSocial(_db);
    public ICatalogosLectura Catalogos => new Catalogos(_db);
}
