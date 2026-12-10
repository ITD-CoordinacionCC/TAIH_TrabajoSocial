using Moq;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;
using Xunit;

namespace TAIH_TrabajoSocial.Test;

// CU-41: reglas de lo que se expone a otros módulos.
public class EstatusSocialHandlerTests
{
    private readonly Mock<IEstatusSocial> _estatus = new();
    private readonly Mock<IRepositoryRead> _read = new();

    public EstatusSocialHandlerTests() => _read.Setup(r => r.EstatusSocial).Returns(_estatus.Object);

    private Task<EstatusSocialEntity> Consultar(EstatusSocialEntity? enBD)
    {
        _estatus.Setup(e => e.Get(1001)).ReturnsAsync(enBD);
        return new ObtenerEstatusSocialHandler(_read.Object).Handle(new ObtenerEstatusSocialQuery(1001), CancellationToken.None);
    }

    [Fact]
    public async Task SinCaso_RegresaSinRegistroNoError()
    {
        var r = await Consultar(null);

        Assert.False(r.TieneRegistro);
    }

    [Fact]
    public async Task CasoMedicoLegal_SoloExponeLaBandera()
    {
        var r = await Consultar(new EstatusSocialEntity
        {
            Caso = Guid.NewGuid(), EstadoCaso = "Abierto", EsMedicoLegal = true,
            Responsable = "TS Demo", NivelSocioeconomico = "Nivel 2", FamiliarResponsable = "Hermana", BanderasRiesgo = 3
        });

        Assert.True(r.TieneRegistro);
        Assert.True(r.EsMedicoLegal);
        Assert.Null(r.Responsable);
        Assert.Null(r.NivelSocioeconomico);
        Assert.Null(r.FamiliarResponsable);
        Assert.Equal(0, r.BanderasRiesgo);
    }

    [Fact]
    public async Task CasoNormal_RegresaElDetalleCompleto()
    {
        var r = await Consultar(new EstatusSocialEntity { Caso = Guid.NewGuid(), Responsable = "TS Demo", BanderasRiesgo = 2 });

        Assert.Equal("TS Demo", r.Responsable);
        Assert.Equal(2, r.BanderasRiesgo);
    }
}
