using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using TAIH_TrabajoSocial.Api.TrabajoSocial;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Infraestructura;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers(options =>
        options.Filters.Add<TAIH_TrabajoSocial.Api.JsonApiEnvelopeFilter>())
    .AddJsonOptions(options =>
        options.JsonSerializerOptions.Converters.Add(
            new System.Text.Json.Serialization.JsonStringEnumConverter()));
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddTrabajoSocial();
builder.Services.AddSwaggerGen();
builder.Services.AddSignalR();   // notificaciones en tiempo real (segundo plano / WebSockets)

// --- Autenticación: validamos el JWT que emite Seguridad (RS256, llaves públicas vía JWKS) ---
// Seguridad firma con su llave PRIVADA; nosotros validamos con su llave PÚBLICA, que se baja
// del JWKS. Ya no hay llave común. Se configura en appsettings -> Auth:Authority o Auth:JwksUrl.
var auth = builder.Configuration.GetSection("Auth");
var authority = auth["Authority"];   // si Seguridad expone OIDC discovery (/.well-known/openid-configuration)
var jwksUrl   = auth["JwksUrl"];      // si solo expone el JWKS crudo (ej. .../.well-known/jwks.json)

builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        if (!string.IsNullOrWhiteSpace(authority))
        {
            // Camino recomendado por Seguridad: con Authority baja y rota el JWKS solo.
            options.Authority = authority;              // ej. http://localhost:5089
            options.RequireHttpsMetadata = false;       // en dev/docker vamos por http
        }
        options.MapInboundClaims = false;   // conserva "sub", "rol", "modulo" tal cual (contrato SEG)

        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,   ValidIssuer = auth["Issuer"],      // hospital-seguridad
            ValidateAudience = true, ValidAudience = auth["Audience"],  // hospital-api
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            RoleClaimType = "rol",   // los roles vienen en el claim "rol" (ej. TS_TRABAJADOR_SOCIAL)
            NameClaimType = "sub",   // el identificador del usuario va en "sub"
            ValidAlgorithms = new[] { SecurityAlgorithms.RsaSha256 },   // solo RS256 (no HS256 ni none)
            ClockSkew = TimeSpan.FromSeconds(30)                        // tolerancia máx. del contrato
        };

        // Si Seguridad solo nos da el JWKS crudo (sin discovery), resolvemos las llaves a mano.
        if (string.IsNullOrWhiteSpace(authority) && !string.IsNullOrWhiteSpace(jwksUrl))
        {
            var jwks = new TAIH_TrabajoSocial.Api.JwksSeguridad(jwksUrl);
            options.TokenValidationParameters.IssuerSigningKeyResolver =
                (_, _, _, _) => jwks.Llaves();
        }
    });

// Capas
builder.Services.AddApplication();        // MediatR + handlers
builder.Services.AddInfraestructura();     // RepositoryRead (réplica) + RepositoryWrite (primaria) + clientes HTTP

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseAuthentication();   // primero autenticar...
app.UseAuthorization();    // ...luego autorizar
app.MapControllers();
app.MapHub<TAIH_TrabajoSocial.Api.Hubs.NotificacionesHub>("/hubs/notificaciones");
app.Run();
