using Moq;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;
using Xunit;

namespace TAIH_TrabajoSocial.Test;

public class IntegracionRealHandlersTests
{
    private static readonly Guid Paciente = Guid.Parse("11111111-1111-4111-8111-111111111111");

    [Fact]
    public async Task ObtenerCirugiasDia_ConPaciente_FiltraYMandaFechaIso()
    {
        var qx = new Mock<IQuirofanoClient>();
        qx.Setup(q => q.ObtenerCirugias("2026-12-12")).ReturnsAsync(new List<CirugiaDto>
        {
            new() { FolioCirugia = "QX-1", PacienteUuid = Paciente },
            new() { FolioCirugia = "QX-2", PacienteUuid = Guid.NewGuid() }
        });

        var r = await new ObtenerCirugiasDiaHandler(qx.Object)
            .Handle(new ObtenerCirugiasDiaQuery(new DateOnly(2026, 12, 12), Paciente), CancellationToken.None);

        Assert.Equal("QX-1", Assert.Single(r).FolioCirugia);
    }

    [Fact]
    public async Task ObtenerCirugiasDia_SinPaciente_RegresaTodoElPrograma()
    {
        var qx = new Mock<IQuirofanoClient>();
        qx.Setup(q => q.ObtenerCirugias(It.IsAny<string>()))
          .ReturnsAsync(new List<CirugiaDto> { new(), new() });

        var r = await new ObtenerCirugiasDiaHandler(qx.Object)
            .Handle(new ObtenerCirugiasDiaQuery(new DateOnly(2026, 12, 12), null), CancellationToken.None);

        Assert.Equal(2, r.Count);
    }

    [Fact]
    public async Task ObtenerPacienteExpediente_DelegaAlClienteDeExpediente()
    {
        var exp = new Mock<IExpedienteClient>();
        exp.Setup(e => e.ObtenerPaciente(Paciente))
           .ReturnsAsync(new ExpedientePacienteDto { PacienteUuid = Paciente, NumeroExpediente = "EXP-1" });

        var r = await new ObtenerPacienteExpedienteHandler(exp.Object)
            .Handle(new ObtenerPacienteExpedienteQuery(Paciente), CancellationToken.None);

        Assert.Equal("EXP-1", r?.NumeroExpediente);
    }
}
