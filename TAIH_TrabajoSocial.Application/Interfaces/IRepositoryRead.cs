namespace TAIH_TrabajoSocial.Application;

// Lecturas: se resuelven contra la RÉPLICA. Lo usan los Query handlers.
public interface IRepositoryRead
{
    IPacientes Pacientes { get; }
    IDerechohabiencia Derechohabiencia { get; }
    ISolicitudes Solicitudes { get; }
    ICasos Casos { get; }
    IEgreso Egreso { get; }
    IExterna Externa { get; }                    // endpoints expuestos (identidad, derechohab, pacientes)

    // Recursos Humanos e Integración (Persona 3)
    IEmpleadosLectura Empleados { get; }
    IOrganizacionLectura Organizacion { get; }
    IJornadaLectura Jornada { get; }
    IEventosLectura Eventos { get; }
    IEstatusSocial EstatusSocial { get; }
    ICatalogosLectura Catalogos { get; }
}
