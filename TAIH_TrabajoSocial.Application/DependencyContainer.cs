using Microsoft.Extensions.DependencyInjection;

namespace TAIH_TrabajoSocial.Application;

public static class DependencyContainer
{
    // Registra MediatR y descubre todos los Handlers de este ensamblado.
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        services.AddMediatR(cfg => cfg.RegisterServicesFromAssembly(typeof(DependencyContainer).Assembly));
        return services;
    }
}
