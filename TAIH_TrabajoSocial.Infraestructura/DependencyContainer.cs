using Microsoft.Extensions.DependencyInjection;
using TAIH_TrabajoSocial.Application;

namespace TAIH_TrabajoSocial.Infraestructura;

public static class DependencyContainer
{
    public static IServiceCollection AddInfraestructura(this IServiceCollection services)
    {
        services.AddScoped<IRepositoryRead, RepositoryRead>();
        services.AddScoped<IRepositoryWrite, RepositoryWrite>();
        return services;
    }
}
