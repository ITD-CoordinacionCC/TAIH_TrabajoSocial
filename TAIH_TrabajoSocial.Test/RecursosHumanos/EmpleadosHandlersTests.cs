using Moq;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;
using Xunit;

namespace TAIH_TrabajoSocial.Test;

public class EmpleadosHandlersTests
{
    private static readonly RespuestaEntity Creado = new() { codigo = CodigoRespuesta.Creado, mensaje = "ok" };
    private readonly Mock<IEmpleadosEscritura> _escritura = new();
    private readonly Mock<IEmpleadosLectura> _lectura = new();
    private readonly Mock<IRepositoryWrite> _write = new();
    private readonly Mock<IRepositoryRead> _read = new();

    public EmpleadosHandlersTests()
    {
        _write.Setup(w => w.Empleados).Returns(_escritura.Object);
        _read.Setup(r => r.Empleados).Returns(_lectura.Object);
    }

    private static AltaEmpleadoCommand Alta(string nombre = "Ana López", string? curp = "lopa900101mdgpnn01")
        => new(nombre, curp, "618-000-0000", Guid.NewGuid(), Guid.NewGuid(), "Base", new DateTime(2026, 12, 1));

    [Fact]
    public async Task Alta_NormalizaCurpYLlamaAlRepositorio()
    {
        _escritura.Setup(e => e.Alta(It.IsAny<AltaEmpleadoCommand>())).ReturnsAsync(Creado);

        var r = await new AltaEmpleadoHandler(_write.Object).Handle(Alta(), CancellationToken.None);

        Assert.Equal(CodigoRespuesta.Creado, r?.codigo);
        _escritura.Verify(e => e.Alta(It.Is<AltaEmpleadoCommand>(c => c.Curp == "LOPA900101MDGPNN01")), Times.Once);
    }

    [Theory]
    [InlineData("", "LOPA900101MDGPNN01", MensajesValidacion.NombreRequerido)]
    [InlineData("Ana", "CURP-MAL", MensajesValidacion.CurpInvalida)]
    public async Task Alta_DatosInvalidos_Regresa400SinTocarBD(string nombre, string curp, string mensaje)
    {
        var r = await new AltaEmpleadoHandler(_write.Object).Handle(Alta(nombre, curp), CancellationToken.None);

        Assert.Equal(CodigoRespuesta.SolicitudInvalida, r?.codigo);
        Assert.Equal(mensaje, r?.mensaje);
        _escritura.Verify(e => e.Alta(It.IsAny<AltaEmpleadoCommand>()), Times.Never);
    }

    [Fact]
    public async Task Actualizar_SinCambios_Regresa400()
    {
        var c = new ActualizarEmpleadoCommand(Guid.NewGuid(), null, null, " ", null);

        var r = await new ActualizarEmpleadoHandler(_write.Object).Handle(c, CancellationToken.None);

        Assert.Equal(MensajesValidacion.SinCambios, r?.mensaje);
        _escritura.Verify(e => e.Actualizar(It.IsAny<ActualizarEmpleadoCommand>()), Times.Never);
    }

    [Fact]
    public async Task Movimiento_SinPuestoNiArea_Regresa400()
    {
        var c = new RegistrarMovimientoCommand(Guid.NewGuid(), null, null, DateTime.Today, "Cambio");

        var r = await new RegistrarMovimientoHandler(_write.Object).Handle(c, CancellationToken.None);

        Assert.Equal(CodigoRespuesta.SolicitudInvalida, r?.codigo);
    }

    [Fact]
    public async Task Baja_DelegaAlRepositorio()
    {
        var c = new BajaEmpleadoCommand(Guid.NewGuid(), "Renuncia", DateTime.Today, Forzar: true);
        _escritura.Setup(e => e.Baja(c)).ReturnsAsync(Creado);

        await new BajaEmpleadoHandler(_write.Object).Handle(c, CancellationToken.None);

        _escritura.Verify(e => e.Baja(c), Times.Once);
    }

    [Fact]
    public async Task ValidarPersonal_EmpleadoInexistente_NoAutorizado()
    {
        _lectura.Setup(l => l.Validar(It.IsAny<Guid>(), It.IsAny<Guid?>())).ReturnsAsync((ValidacionPersonalEntity?)null);

        var r = await new ValidarPersonalHandler(_read.Object).Handle(new ValidarPersonalQuery(Guid.NewGuid(), null), CancellationToken.None);

        Assert.False(r.Autorizado);
    }

    [Theory]
    [InlineData(true, true, true)]
    [InlineData(false, true, false)]  // inactivo
    [InlineData(true, false, false)]  // de otra área
    public async Task ValidarPersonal_AutorizaSoloActivoDelArea(bool activo, bool area, bool esperado)
    {
        _lectura.Setup(l => l.Validar(It.IsAny<Guid>(), It.IsAny<Guid?>()))
                .ReturnsAsync(new ValidacionPersonalEntity { EsActivo = activo, PerteneceArea = area });

        var r = await new ValidarPersonalHandler(_read.Object).Handle(new ValidarPersonalQuery(Guid.NewGuid(), Guid.NewGuid()), CancellationToken.None);

        Assert.Equal(esperado, r.Autorizado);
    }

    [Fact]
    public async Task ObtenerEmpleados_EstadoInvalido_NoFiltraPorEstado()
    {
        _lectura.Setup(l => l.Get(null, null)).ReturnsAsync(new List<EmpleadoEntity>());

        await new ObtenerEmpleadosHandler(_read.Object).Handle(new ObtenerEmpleadosQuery(null, "otro"), CancellationToken.None);

        _lectura.Verify(l => l.Get(null, null), Times.Once);
    }

    [Fact]
    public async Task TrabajadoresSociales_SinFecha_UsaHoy()
    {
        _lectura.Setup(l => l.GetTrabajadoresSociales(DateTime.Today)).ReturnsAsync(new List<TrabajadorSocialEntity>());

        await new ObtenerTrabajadoresSocialesHandler(_read.Object).Handle(new ObtenerTrabajadoresSocialesQuery(null), CancellationToken.None);

        _lectura.Verify(l => l.GetTrabajadoresSociales(DateTime.Today), Times.Once);
    }
}

public class ObtenerPersonalHandlerTests
{
    [Fact]
    public async Task QX05_ConsultaPersonalPorUuid()
    {
        var uuid = Guid.NewGuid();
        var lectura = new Mock<IEmpleadosLectura>();
        lectura.Setup(l => l.GetPersonal(uuid)).ReturnsAsync(new PersonalEntity { PersonalUuid = uuid, Activo = true });
        var read = new Mock<IRepositoryRead>();
        read.Setup(r => r.Empleados).Returns(lectura.Object);

        var r = await new ObtenerPersonalHandler(read.Object).Handle(new ObtenerPersonalQuery(uuid), CancellationToken.None);

        Assert.True(r!.Activo);
        Assert.Equal(uuid, r.PersonalUuid);
    }
}
