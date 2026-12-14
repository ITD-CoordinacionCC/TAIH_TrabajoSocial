using Microsoft.Extensions.Configuration;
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
        services.AddScoped<IIntegracionExterna, IntegracionExterna>();   // stubs simulados (CU-32/33/35/36)

        // Token de servicio (para llamar a otros módulos con la llave común)
        services.AddSingleton<ITokenServicio, TokenServicio>();

        // Clientes HTTP reales (URLs en appsettings -> Externa:*)
        services.AddHttpClient<IExpedienteClient, ExpedienteClient>((sp, c) =>
        {
            var url = sp.GetRequiredService<IConfiguration>()["Externa:ExpedienteUrl"];
            if (!string.IsNullOrWhiteSpace(url)) c.BaseAddress = new Uri(url);
            c.Timeout = TimeSpan.FromSeconds(5);
        });
        services.AddHttpClient<IQuirofanoClient, QuirofanoClient>((sp, c) =>
        {
            var url = sp.GetRequiredService<IConfiguration>()["Externa:QuirofanoUrl"];
            if (!string.IsNullOrWhiteSpace(url)) c.BaseAddress = new Uri(url);
            c.Timeout = TimeSpan.FromSeconds(5);
        });
        services.AddHttpClient<IPisoClient, PisoClient>((sp, c) =>
        {
            var url = sp.GetRequiredService<IConfiguration>()["Externa:PisoUrl"];
            if (!string.IsNullOrWhiteSpace(url)) c.BaseAddress = new Uri(url);
            c.Timeout = TimeSpan.FromSeconds(5);
        });
        services.AddSingleton<TokenConsultaExterna>();
        services.AddHttpClient<IConsultaExternaClient, ConsultaExternaClient>((sp, c) =>
        {
            var url = sp.GetRequiredService<IConfiguration>()["Externa:ConsultaExternaUrl"];
            if (!string.IsNullOrWhiteSpace(url)) c.BaseAddress = new Uri(url);
            c.Timeout = TimeSpan.FromSeconds(5);
        });
        services.AddHttpClient<IAlmacenClient, AlmacenClient>((sp, c) =>
        {
            var url = sp.GetRequiredService<IConfiguration>()["Externa:AlmacenUrl"];
            if (!string.IsNullOrWhiteSpace(url)) c.BaseAddress = new Uri(url);
            c.Timeout = TimeSpan.FromSeconds(5);
        });

        return services;
    }
}
