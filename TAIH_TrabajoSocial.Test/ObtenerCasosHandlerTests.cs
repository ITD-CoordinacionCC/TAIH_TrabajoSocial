using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;
using TAIH_TrabajoSocial.Test.Fakes;
using Xunit;

namespace TAIH_TrabajoSocial.Test;

public class ObtenerCasosHandlerTests
{
    [Fact]
    public async Task Handle_SoloDevuelveCasosDelPacienteSolicitado()
    {
        // Arrange: dos casos de pacientes distintos
        var datos = new List<CasoEntity>
        {
            new() { IdPaciente = 7, Episodio = "EP-7", Estado = "abierto" },
            new() { IdPaciente = 9, Episodio = "EP-9", Estado = "abierto" },
        };
        var read = new FakeRepositoryRead(new FakeCasos(datos));
        var handler = new ObtenerCasosHandler(read);

        // Act
        var resultado = await handler.Handle(new ObtenerCasosQuery(7), CancellationToken.None);

        // Assert: filtro correcto por paciente
        Assert.Single(resultado);
        Assert.Equal("EP-7", resultado[0].Episodio);
    }
}
