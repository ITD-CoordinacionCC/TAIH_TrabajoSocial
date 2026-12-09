using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public interface IEstudios
{
    Task<RespuestaEntity?> Post(Guid caso, string nivel, decimal? ingresoFamiliar, int? dependientes,
                                string? vivienda, string? ocupacion, bool esProvisional, Guid? empleado);
}
