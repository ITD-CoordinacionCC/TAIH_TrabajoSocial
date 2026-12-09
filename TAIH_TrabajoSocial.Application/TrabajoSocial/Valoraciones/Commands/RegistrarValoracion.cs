using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public record RegistrarValoracionCommand(
    Guid Caso,
    TipoValoracion Tipo,
    string? CondicionesFamiliares,
    string? CondicionesSociales,
    string? CondicionesCulturales,
    Guid? Empleado) : IRequest<RespuestaEntity?>;

public class RegistrarValoracionHandler : IRequestHandler<RegistrarValoracionCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public RegistrarValoracionHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(RegistrarValoracionCommand c, CancellationToken ct)
        => _write.Valoraciones.Post(c.Caso, c.Tipo.ToString(), c.CondicionesFamiliares,
                                    c.CondicionesSociales, c.CondicionesCulturales, c.Empleado);
}
