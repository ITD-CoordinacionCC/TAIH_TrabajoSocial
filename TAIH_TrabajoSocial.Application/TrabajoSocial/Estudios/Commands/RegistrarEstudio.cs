using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public record RegistrarEstudioCommand(
    Guid Caso,
    string Nivel,
    decimal? IngresoFamiliar,
    int? Dependientes,
    string? Vivienda,
    string? Ocupacion,
    bool EsProvisional,
    Guid? Empleado) : IRequest<RespuestaEntity?>;

public class RegistrarEstudioHandler : IRequestHandler<RegistrarEstudioCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public RegistrarEstudioHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(RegistrarEstudioCommand c, CancellationToken ct)
        => _write.Estudios.Post(c.Caso, c.Nivel, c.IngresoFamiliar, c.Dependientes,
                                c.Vivienda, c.Ocupacion, c.EsProvisional, c.Empleado);
}
