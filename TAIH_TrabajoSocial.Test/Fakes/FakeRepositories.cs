using TAIH_TrabajoSocial.Application;

namespace TAIH_TrabajoSocial.Test.Fakes;

public class FakeRepositoryRead : IRepositoryRead
{
    public FakeRepositoryRead(ICasos casos) => Casos = casos;
    public ICasos Casos { get; }

    public IPacientes Pacientes => throw new NotImplementedException();
    public IDerechohabiencia Derechohabiencia => throw new NotImplementedException();
    public ISolicitudes Solicitudes => throw new NotImplementedException();
    public IEgreso Egreso => throw new NotImplementedException();
    public IExterna Externa => throw new NotImplementedException();
    public IEmpleadosLectura Empleados => throw new NotImplementedException();
    public IOrganizacionLectura Organizacion => throw new NotImplementedException();
    public IJornadaLectura Jornada => throw new NotImplementedException();
    public IEventosLectura Eventos => throw new NotImplementedException();
    public IEstatusSocial EstatusSocial => throw new NotImplementedException();
    public ICatalogosLectura Catalogos => throw new NotImplementedException();
}

public class FakeRepositoryWrite : IRepositoryWrite
{
    public FakeRepositoryWrite(ICasos casos) => Casos = casos;
    public ICasos Casos { get; }

    public IDerechohabiencia Derechohabiencia => throw new NotImplementedException();
    public ISolicitudes Solicitudes => throw new NotImplementedException();
    public IValoraciones Valoraciones => throw new NotImplementedException();
    public IEstudios Estudios => throw new NotImplementedException();
    public ISolicitudesIntervencion SolicitudesIntervencion => throw new NotImplementedException();
    public IAvisosExternos AvisosExternos => throw new NotImplementedException();
    public IEmpleadosEscritura Empleados => throw new NotImplementedException();
    public IOrganizacionEscritura Organizacion => throw new NotImplementedException();
    public IJornadaEscritura Jornada => throw new NotImplementedException();
    public IEventosEscritura Eventos => throw new NotImplementedException();
    public ICatalogosEscritura Catalogos => throw new NotImplementedException();
}
