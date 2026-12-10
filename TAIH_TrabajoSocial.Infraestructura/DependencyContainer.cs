using Microsoft.Extensions.DependencyInjection;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Infraestructura.Integracion;

namespace TAIH_TrabajoSocial.Infraestructura;

public static class DependencyContainer
{
    public static IServiceCollection AddInfraestructura(this IServiceCollection services)
    {
        services.AddScoped<IRepositoryRead, RepositoryRead>();
        services.AddScoped<IRepositoryWrite, RepositoryWrite>();
        services.AddScoped<IIntegracionExterna, IntegracionExterna>();   // stubs de integración (CU-32/33/35/36)
        return services;
    }
}
