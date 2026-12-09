using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;
using TAIH_TrabajoSocial.Test.Fakes;
using Xunit;

namespace TAIH_TrabajoSocial.Test;

public class AbrirCasoHandlerTests
{
    [Fact]
    public async Task Handle_RegresaRespuestaDelRepositorio()
    {
        // Arrange: el SP (simulado) responde 201
        var esperado = new RespuestaEntity { codigo = "201", mensaje = "Caso creado" };
        var write = new FakeRepositoryWrite(new FakeCasos(respuestaPost: esperado));
        var handler = new AbrirCasoHandler(write);

        // Act
        var resultado = await handler.Handle(
            new AbrirCasoCommand(7, "EP-7", "urgencias", null), CancellationToken.None);

        // Assert
        Assert.NotNull(resultado);
        Assert.Equal("201", resultado!.codigo);
        Assert.Equal("Caso creado", resultado.mensaje);
    }
}
