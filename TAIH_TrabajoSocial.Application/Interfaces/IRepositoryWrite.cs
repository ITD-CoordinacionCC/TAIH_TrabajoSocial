namespace TAIH_TrabajoSocial.Application;

// Escrituras: se resuelven contra la PRIMARIA. Lo usan los Command handlers.
public interface IRepositoryWrite
{
    IDerechohabiencia Derechohabiencia { get; }
    ISolicitudes Solicitudes { get; }
    ICasos Casos { get; }
    IValoraciones Valoraciones { get; }
    IEstudios Estudios { get; }
    ISolicitudesIntervencion SolicitudesIntervencion { get; }   // intake de Piso/Urgencias (primaria)
    IAvisosExternos AvisosExternos { get; }                     // avisos de Urgencias/otros (primaria)

    // Recursos Humanos e Integración (Persona 3)
    IEmpleadosEscritura Empleados { get; }
    IOrganizacionEscritura Organizacion { get; }
    IJornadaEscritura Jornada { get; }
    IEventosEscritura Eventos { get; }
    ICatalogosEscritura Catalogos { get; }
}
