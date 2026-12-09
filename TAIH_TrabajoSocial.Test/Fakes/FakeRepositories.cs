using TAIH_TrabajoSocial.Application;

namespace TAIH_TrabajoSocial.Test.Fakes;

// Solo exponemos lo que el test usa (Casos). El resto lanza NotImplemented
// porque estos handlers no lo tocan; si mas adelante pruebas otro handler,
// agregas aqui el fake que corresponda.
public class FakeRepositoryRead : IRepositoryRead
{
    public FakeRepositoryRead(ICasos casos) => Casos = casos;
    public ICasos Casos { get; }

    public IPacientes Pacientes => throw new NotImplementedException();
    public IDerechohabiencia Derechohabiencia => throw new NotImplementedException();
    public ISolicitudes Solicitudes => throw new NotImplementedException();
}

public class FakeRepositoryWrite : IRepositoryWrite
{
    public FakeRepositoryWrite(ICasos casos) => Casos = casos;
    public ICasos Casos { get; }

    public IDerechohabiencia Derechohabiencia => throw new NotImplementedException();
    public ISolicitudes Solicitudes => throw new NotImplementedException();
    public IValoraciones Valoraciones => throw new NotImplementedException();
    public IEstudios Estudios => throw new NotImplementedException();
}
