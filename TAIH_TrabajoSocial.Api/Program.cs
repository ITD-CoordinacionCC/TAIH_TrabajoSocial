using TAIH_TrabajoSocial.Api.TrabajoSocial;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Infraestructura;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers()
    .AddJsonOptions(options =>
        options.JsonSerializerOptions.Converters.Add(
            new System.Text.Json.Serialization.JsonStringEnumConverter()));
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddTrabajoSocial();
builder.Services.AddSwaggerGen();

// Capas
builder.Services.AddApplication();        // MediatR + handlers
builder.Services.AddInfraestructura();     // RepositoryRead (réplica) + RepositoryWrite (primaria)

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseAuthorization();
app.MapControllers();
app.Run();
