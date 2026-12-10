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
    public IPersonal Personal => throw new NotImplementedException();   // nuevo miembro (QX-05)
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
