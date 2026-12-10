using Microsoft.Extensions.DependencyInjection;
using TAIH_TrabajoSocial.Application.TrabajoSocial;
using TAIH_TrabajoSocial.Infraestructura.TrabajoSocial;

namespace TAIH_TrabajoSocial.Api.TrabajoSocial;

public static class RegistroTrabajoSocial
{
    public static IServiceCollection AddTrabajoSocial(this IServiceCollection services)
    {
        services.AddAuthorization(options =>
        {
            options.AddPolicy("TrabajoSocial", policy =>
                policy.RequireAuthenticatedUser().RequireRole("TrabajadorSocial", "CoordinadorTrabajoSocial"));
            options.AddPolicy("TrabajoSocial.DictamenQuirofano", policy =>
                policy.RequireAuthenticatedUser().RequireClaim("permiso", "trabajo-social:dictamen:leer"));
            options.AddPolicy("TrabajoSocial.FormatoPiso", policy =>
                policy.RequireAuthenticatedUser().RequireClaim("permiso", "trabajo-social:egreso-rn:leer"));
        });
        services.AddScoped<RepositorioEscritura>();
        services.AddScoped<IRepositorioEscritura>(sp => sp.GetRequiredService<RepositorioEscritura>());
        services.AddScoped<IRepositorioLectura, RepositorioLectura>();
        return services;
    }

    public static IServiceCollection AddEntregasTrabajoSocial(this IServiceCollection services)
    {
        services.AddHostedService<EntregaEventosWorker>();
        return services;
    }
}
