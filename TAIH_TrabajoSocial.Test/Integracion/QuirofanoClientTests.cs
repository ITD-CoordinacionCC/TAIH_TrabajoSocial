using System.Net;
using System.Text;
using Microsoft.Extensions.Logging;
using Moq;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Infraestructura.Integracion;
using Xunit;

namespace TAIH_TrabajoSocial.Test;

public class QuirofanoClientTests
{
    private sealed class Respuesta(HttpStatusCode estado, string cuerpo) : HttpMessageHandler
    {
        public List<HttpRequestMessage> Peticiones { get; } = [];

        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            Peticiones.Add(request);
            return Task.FromResult(new HttpResponseMessage(estado) { Content = new StringContent(cuerpo, Encoding.UTF8, "application/json") });
        }
    }

    private static QuirofanoClient Crear(Respuesta red, Mock<ILogger<QuirofanoClient>> log)
    {
        var token = new Mock<ITokenServicio>();
        token.Setup(t => t.GenerarTokenServicio()).Returns("token-de-seguridad");
        return new QuirofanoClient(new HttpClient(red) { BaseAddress = new Uri("http://quirofano") }, token.Object, log.Object);
    }

    [Fact]
    public async Task ObtenerCirugias_MandaElTokenDeSeguridadYLeeLaLista()
    {
        var red = new Respuesta(HttpStatusCode.OK,
            """{"data":{"type":"cirugias","attributes":[{"folioCirugia":"QX-1","pacienteUuid":"11111111-1111-4111-8111-111111111111"}]}}""");

        var cirugias = await Crear(red, new()).ObtenerCirugias("2026-12-14");

        Assert.Equal("QX-1", Assert.Single(cirugias).FolioCirugia);
        Assert.Equal("Bearer token-de-seguridad", Assert.Single(red.Peticiones).Headers.Authorization?.ToString());
    }

    [Fact]
    public async Task ObtenerCirugias_SiQuirofanoRechaza_RegresaVacioYLoAnota()
    {
        var log = new Mock<ILogger<QuirofanoClient>>();
        var red = new Respuesta(HttpStatusCode.Unauthorized, "{}");

        Assert.Empty(await Crear(red, log).ObtenerCirugias("2026-12-14"));

        Assert.Single(red.Peticiones);
        log.Verify(l => l.Log(LogLevel.Warning, It.IsAny<EventId>(), It.IsAny<It.IsAnyType>(),
            It.IsAny<Exception?>(), It.IsAny<Func<It.IsAnyType, Exception?, string>>()), Times.Once);
    }
}
