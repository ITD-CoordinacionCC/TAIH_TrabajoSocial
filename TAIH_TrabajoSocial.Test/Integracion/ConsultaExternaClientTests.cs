using System.Net;
using System.Text;
using Moq;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Infraestructura.Integracion;
using Xunit;

namespace TAIH_TrabajoSocial.Test;

public class ConsultaExternaClientTests
{
    private sealed class RespuestaFija(HttpStatusCode status, string json) : HttpMessageHandler
    {
        public HttpRequestMessage? Peticion { get; private set; }
        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken ct)
        {
            Peticion = request;
            return Task.FromResult(new HttpResponseMessage(status)
            {
                Content = new StringContent(json, Encoding.UTF8, "application/json")
            });
        }
    }

    private static (ConsultaExternaClient cliente, RespuestaFija handler) Crear(string json, HttpStatusCode status = HttpStatusCode.OK)
    {
        var handler = new RespuestaFija(status, json);
        var token = new Mock<ITokenServicio>();
        token.Setup(t => t.GenerarTokenServicio()).Returns("tk");
        var http = new HttpClient(handler) { BaseAddress = new Uri("http://ce.test") };
        return (new ConsultaExternaClient(http, token.Object), handler);
    }

    [Fact]
    public async Task ObtenerCitas_FormatoRealDeCE_ArregloDeRecursos_LeeTodasLasCitas()
    {
        const string json = """
        { "data": [
          { "type": "cita", "attributes": { "clave": "aaaaaaaa-0000-4000-8000-000000000001", "fecha": "2026-12-01", "horaInicio": "09:30:00", "especialidad": "Medicina Interna", "estado": "ATENDIDA", "asistio": true } },
          { "type": "cita", "attributes": { "clave": "aaaaaaaa-0000-4000-8000-000000000002", "fecha": "2026-12-20", "horaInicio": "10:00:00", "especialidad": "Cardiologia", "estado": "AGENDADA", "asistio": false } }
        ] }
        """;
        var (cliente, handler) = Crear(json);

        var citas = await cliente.ObtenerCitas(Guid.Parse("11111111-1111-4111-8111-111111111111"));

        Assert.Equal(2, citas.Count);
        Assert.Equal(new DateTime(2026, 12, 1, 9, 30, 0), citas[0].Fecha);
        Assert.True(citas[0].Asistio);
        Assert.Equal("Cardiologia", citas[1].Especialidad);
        Assert.False(citas[1].Asistio);
        Assert.Equal("/api/externa/v1/pacientes/11111111-1111-4111-8111-111111111111/citas", handler.Peticion!.RequestUri!.AbsolutePath);
        Assert.Equal("Bearer tk", handler.Peticion.Headers.Authorization!.ToString());
    }

    [Fact]
    public async Task ObtenerCitas_FormatoAnterior_ListaDentroDeAttributes_SigueFuncionando()
    {
        const string json = """
        { "data": { "type": "cita", "attributes": [ { "fecha": "2026-12-05", "especialidad": "Pediatria", "estado": "ATENDIDA" } ] } }
        """;
        var (cliente, _) = Crear(json);

        var citas = await cliente.ObtenerCitas(Guid.NewGuid());

        Assert.Single(citas);
        Assert.True(citas[0].Asistio);   // derivado del estado porque no vino "asistio"
    }

    [Fact]
    public async Task ObtenerCitas_CERespondeError_RegresaListaVacia()
    {
        var (cliente, _) = Crear("""{ "errors": [] }""", HttpStatusCode.Unauthorized);

        Assert.Empty(await cliente.ObtenerCitas(Guid.NewGuid()));
    }
}
