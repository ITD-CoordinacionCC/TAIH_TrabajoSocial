using Moq;
using TAIH_TrabajoSocial.Application;
using Xunit;

namespace TAIH_TrabajoSocial.Test;

public class EventosHandlersTests
{
    private readonly Mock<IEventosEscritura> _escritura = new();
    private readonly Mock<IEventosLectura> _lectura = new();
    private readonly Mock<IRepositoryWrite> _write = new();
    private readonly Mock<IRepositoryRead> _read = new();

    public EventosHandlersTests()
    {
        _write.Setup(w => w.Eventos).Returns(_escritura.Object);
        _read.Setup(r => r.Eventos).Returns(_lectura.Object);
    }

    [Theory]
    [InlineData("AltaProgramada", "altaProgramada")]  // CU-37
    [InlineData("defuncion", "defuncion")]            // CU-38
    [InlineData("ALTAVOLUNTARIA", "altaVoluntaria")]  // CU-39
    [InlineData("Inasistencia", "inasistencia")]      // CU-40
    public async Task Recibir_GuardaTipoEnFormatoDelSP(string tipo, string esperado)
    {
        await new RecibirEventoHandler(_write.Object)
            .Handle(new RecibirEventoCommand(1001, tipo, "Piso"), CancellationToken.None);

        _escritura.Verify(e => e.Recibir(It.Is<RecibirEventoCommand>(c => c.Tipo == esperado)), Times.Once);
    }

    [Theory]
    [InlineData(0, "defuncion", "Piso", MensajesValidacion.PacienteInvalido)]
    [InlineData(1001, "defuncion", "", MensajesValidacion.ModuloRequerido)]
    [InlineData(1001, "traslado", "Piso", MensajesValidacion.TipoEventoInvalido)]
    public async Task Recibir_Invalido_Regresa400(int paciente, string tipo, string modulo, string mensaje)
    {
        var r = await new RecibirEventoHandler(_write.Object)
            .Handle(new RecibirEventoCommand(paciente, tipo, modulo), CancellationToken.None);

        Assert.Equal(mensaje, r?.mensaje);
        _escritura.Verify(e => e.Recibir(It.IsAny<RecibirEventoCommand>()), Times.Never);
    }

    [Fact]
    public async Task ObtenerEventos_FiltraConFormatoDelSP()
    {
        await new ObtenerEventosHandler(_read.Object).Handle(new ObtenerEventosQuery("Abandono", false), CancellationToken.None);

        _lectura.Verify(l => l.Get("abandono", false), Times.Once);
    }
}
