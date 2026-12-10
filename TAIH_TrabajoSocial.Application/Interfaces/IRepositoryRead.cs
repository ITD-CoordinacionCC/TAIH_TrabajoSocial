namespace TAIH_TrabajoSocial.Application;

// Lecturas: se resuelven contra la RÉPLICA. Lo usan los Query handlers.
public interface IRepositoryRead
{
    IPacientes Pacientes { get; }
    IDerechohabiencia Derechohabiencia { get; }
    ISolicitudes Solicitudes { get; }
    ICasos Casos { get; }
    IEgreso Egreso { get; }
    IPersonal Personal { get; }                 // QX-05
}
