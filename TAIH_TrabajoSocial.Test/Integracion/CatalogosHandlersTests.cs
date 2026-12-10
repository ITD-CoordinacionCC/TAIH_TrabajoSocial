using Moq;
using TAIH_TrabajoSocial.Application;
using Xunit;

namespace TAIH_TrabajoSocial.Test;

public class CatalogosHandlersTests
{
    private readonly Mock<ICatalogosEscritura> _escritura = new();
    private readonly Mock<IRepositoryWrite> _write = new();

    public CatalogosHandlersTests() => _write.Setup(w => w.Catalogos).Returns(_escritura.Object);

    [Fact]
    public async Task RegistrarPrioridad_SinNombre_Regresa400()
    {
        var r = await new RegistrarPrioridadHandler(_write.Object)
            .Handle(new RegistrarPrioridadCommand("", null), CancellationToken.None);

        Assert.Equal(MensajesValidacion.NombreRequerido, r?.mensaje);
    }

    [Fact]
    public async Task ActualizarNivel_ConDescripcion_LlamaAlRepositorio()
    {
        await new ActualizarNivelHandler(_write.Object)
            .Handle(new ActualizarNivelCommand("Nivel 1", "Muy vulnerable"), CancellationToken.None);

        _escritura.Verify(e => e.ActualizarNivel(new CatalogoCommand("Nivel 1", "Muy vulnerable")), Times.Once);
    }
}
