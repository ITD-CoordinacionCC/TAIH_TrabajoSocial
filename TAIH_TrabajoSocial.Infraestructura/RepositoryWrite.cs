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
    public ISolicitudesIntervencion SolicitudesIntervencion => new SolicitudesIntervencion(_db);
    public IAvisosExternos AvisosExternos => new AvisosExternos(_db);

    // Recursos Humanos e Integración (Persona 3)
    public IEmpleadosEscritura Empleados => new Empleados(_db);
    public IOrganizacionEscritura Organizacion => new Organizacion(_db);
    public IJornadaEscritura Jornada => new Jornada(_db);
    public IEventosEscritura Eventos => new Eventos(_db);
    public ICatalogosEscritura Catalogos => new Catalogos(_db);
}
