using TAIH_TrabajoSocial.Domain;
using Xunit;

namespace TAIH_TrabajoSocial.Test;

public class RespuestaEntityTests
{
    [Fact]
    public void Propiedades_SeAsignanYSeLeen()
    {
        var r = new RespuestaEntity { codigo = "200", mensaje = "ok" };
        Assert.Equal("200", r.codigo);
        Assert.Equal("ok", r.mensaje);
    }
}
