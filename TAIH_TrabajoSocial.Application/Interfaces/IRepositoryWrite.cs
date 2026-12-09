namespace TAIH_TrabajoSocial.Application;

// Escrituras: se resuelven contra la PRIMARIA. Lo usan los Command handlers.
public interface IRepositoryWrite
{
    IDerechohabiencia Derechohabiencia { get; }
    ISolicitudes Solicitudes { get; }
    ICasos Casos { get; }
    IValoraciones Valoraciones { get; }
    IEstudios Estudios { get; }
}
