using Microsoft.Extensions.DependencyInjection;
using TAIH_TrabajoSocial.Application.TrabajoSocial;
using TAIH_TrabajoSocial.Infraestructura.TrabajoSocial;

namespace TAIH_TrabajoSocial.Api.TrabajoSocial;

public static class RegistroTrabajoSocial
{
    // Roles que emite Seguridad (claim "rol", formato MODULO_ROL):
    //   TS_TRABAJADOR_SOCIAL  y  TS_ADMIN
    private const string Trabajador = "TS_TRABAJADOR_SOCIAL";
    private const string Admin = "TS_ADMIN";

    public static IServiceCollection AddTrabajoSocial(this IServiceCollection services)
    {
        services.AddAuthorization(options =>
        {
            options.AddPolicy("TrabajoSocial", policy =>
                policy.RequireAuthenticatedUser().RequireRole(Trabajador, Admin));

            // Seguridad aún no maneja "permiso"/scopes -> por ahora estas van por rol.
            // Cuando Seguridad agregue permisos, se puede volver a RequireClaim("permiso", ...).
            options.AddPolicy("TrabajoSocial.DictamenQuirofano", policy =>
                policy.RequireAuthenticatedUser().RequireRole(Trabajador, Admin));
            options.AddPolicy("TrabajoSocial.FormatoPiso", policy =>
                policy.RequireAuthenticatedUser().RequireRole(Trabajador, Admin));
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
