using Moq;
using TAIH_TrabajoSocial.Application;
using Xunit;

namespace TAIH_TrabajoSocial.Test;

public class OrganizacionHandlersTests
{
    private readonly Mock<IOrganizacionEscritura> _escritura = new();
    private readonly Mock<IRepositoryWrite> _write = new();

    public OrganizacionHandlersTests() => _write.Setup(w => w.Organizacion).Returns(_escritura.Object);

    [Theory]
    [InlineData(0)]
    [InlineData(-3)]
    public async Task Plazas_CantidadNoPositiva_Regresa400(int cantidad)
    {
        var r = await new RegistrarPlazasHandler(_write.Object)
            .Handle(new RegistrarPlazasCommand(Guid.NewGuid(), Guid.NewGuid(), cantidad), CancellationToken.None);

        Assert.Equal(MensajesValidacion.CantidadInvalida, r?.mensaje);
    }

    [Fact]
    public async Task Puesto_SinRol_Regresa400()
    {
        var r = await new RegistrarPuestoHandler(_write.Object)
            .Handle(new RegistrarPuestoCommand("Auxiliar", " ", null), CancellationToken.None);

        Assert.Equal(MensajesValidacion.RolRequerido, r?.mensaje);
    }

    [Fact]
    public async Task ActualizarArea_SoloInactivar_EsCambioValido()
    {
        var c = new ActualizarAreaCommand(Guid.NewGuid(), null, null, null, null, Activa: false);

        await new ActualizarAreaHandler(_write.Object).Handle(c, CancellationToken.None);

        _escritura.Verify(e => e.ActualizarArea(c), Times.Once);
    }

    [Fact]
    public async Task ActualizarPuesto_SinCambios_Regresa400()
    {
        var r = await new ActualizarPuestoHandler(_write.Object)
            .Handle(new ActualizarPuestoCommand(Guid.NewGuid(), null, null, null, null), CancellationToken.None);

        Assert.Equal(MensajesValidacion.SinCambios, r?.mensaje);
    }
}
