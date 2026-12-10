using Moq;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;
using Xunit;

namespace TAIH_TrabajoSocial.Test;

public class JornadaHandlersTests
{
    private readonly Mock<IJornadaEscritura> _escritura = new();
    private readonly Mock<IJornadaLectura> _lectura = new();
    private readonly Mock<IRepositoryWrite> _write = new();
    private readonly Mock<IRepositoryRead> _read = new();

    public JornadaHandlersTests()
    {
        _write.Setup(w => w.Jornada).Returns(_escritura.Object);
        _read.Setup(r => r.Jornada).Returns(_lectura.Object);
    }

    [Fact]
    public async Task Incidencia_NormalizaTipoAntesDeGuardar()
    {
        var c = new RegistrarIncidenciaCommand(Guid.NewGuid(), "vacaciones", DateTime.Today, DateTime.Today.AddDays(2), null, null);

        await new RegistrarIncidenciaHandler(_write.Object).Handle(c, CancellationToken.None);

        _escritura.Verify(e => e.RegistrarIncidencia(It.Is<RegistrarIncidenciaCommand>(i => i.Tipo == "Vacaciones")), Times.Once);
    }

    [Theory]
    [InlineData("Licencia", 0, MensajesValidacion.TipoIncidenciaInvalido)]
    [InlineData("Permiso", -1, MensajesValidacion.RangoFechasInvalido)]
    public async Task Incidencia_Invalida_Regresa400(string tipo, int diasFin, string mensaje)
    {
        var c = new RegistrarIncidenciaCommand(Guid.NewGuid(), tipo, DateTime.Today, DateTime.Today.AddDays(diasFin), null, null);

        var r = await new RegistrarIncidenciaHandler(_write.Object).Handle(c, CancellationToken.None);

        Assert.Equal(mensaje, r?.mensaje);
        _escritura.Verify(e => e.RegistrarIncidencia(It.IsAny<RegistrarIncidenciaCommand>()), Times.Never);
    }

    [Theory]
    [InlineData("PorAutorizar")]
    [InlineData("Cancelada")]
    public async Task ResolverIncidencia_SoloAutorizarORechazar(string estado)
    {
        var r = await new ResolverIncidenciaHandler(_write.Object)
            .Handle(new ResolverIncidenciaCommand(Guid.NewGuid(), estado), CancellationToken.None);

        Assert.Equal(MensajesValidacion.ResolucionIncidenciaInvalida, r?.mensaje);
    }

    [Fact]
    public async Task ResolverIncidencia_Autorizada_LlamaAlRepositorio()
    {
        var uuid = Guid.NewGuid();

        await new ResolverIncidenciaHandler(_write.Object).Handle(new ResolverIncidenciaCommand(uuid, "autorizada"), CancellationToken.None);

        _escritura.Verify(e => e.ResolverIncidencia(uuid, nameof(EstadoIncidencia.Autorizada)), Times.Once);
    }

    [Fact]
    public async Task Asistencia_TipoInvalido_Regresa400()
    {
        var c = new RegistrarAsistenciaCommand(Guid.NewGuid(), DateTime.Today, new TimeSpan(7, 0, 0), "Comida");

        var r = await new RegistrarAsistenciaHandler(_write.Object).Handle(c, CancellationToken.None);

        Assert.Equal(MensajesValidacion.TipoAsistenciaInvalido, r?.mensaje);
    }

    [Fact]
    public async Task Asistencia_RangoInvertido_RegresaListaVaciaSinConsultar()
    {
        var q = new ObtenerAsistenciaQuery(null, null, DateTime.Today, DateTime.Today.AddDays(-1));

        var r = await new ObtenerAsistenciaHandler(_read.Object).Handle(q, CancellationToken.None);

        Assert.Empty(r);
        _lectura.Verify(l => l.GetAsistencia(It.IsAny<ObtenerAsistenciaQuery>()), Times.Never);
    }

    [Fact]
    public async Task AsignarTurno_SinTurno_Regresa400()
    {
        var c = new AsignarTurnoCommand(Guid.NewGuid(), "", Guid.NewGuid(), DateTime.Today);

        var r = await new AsignarTurnoHandler(_write.Object).Handle(c, CancellationToken.None);

        Assert.Equal(MensajesValidacion.TurnoRequerido, r?.mensaje);
    }
}
