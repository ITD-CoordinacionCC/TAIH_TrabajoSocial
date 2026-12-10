using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;
using Xunit;

namespace TAIH_TrabajoSocial.Test;

public class ValidacionesExtensionsTests
{
    [Theory]
    [InlineData("GOPA900101HDGRRL09", true)]
    [InlineData(null, true)]                  // opcional
    [InlineData("GOPA900101XDGRRL09", false)] // sexo inválido
    [InlineData("gopa900101hdgrrl09", false)] // minúsculas
    [InlineData("ABC", false)]
    public void EsCurpValida_ValidaFormato(string? curp, bool esperado)
        => Assert.Equal(esperado, curp.EsCurpValida());

    [Theory]
    [InlineData("vacaciones", true)]
    [InlineData("Incapacidad", true)]
    [InlineData("1", false)]                  // no se aceptan números
    [InlineData("Licencia", false)]
    [InlineData("", false)]
    public void TryEnum_SoloAceptaNombresDelEnum(string valor, bool esperado)
        => Assert.Equal(esperado, valor.TryEnum(out TipoIncidencia _));

    [Fact]
    public void ACamelCase_ConvierteNombreDelEnum()
        => Assert.Equal("altaProgramada", TipoEventoRecibido.AltaProgramada.ToString().ACamelCase());

    [Fact]
    public void RangoValido_RechazaFinAnteriorAlInicio()
        => Assert.False(new DateTime(2026, 12, 10).RangoValido(new DateTime(2026, 12, 9)));
}
