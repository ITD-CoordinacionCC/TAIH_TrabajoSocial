using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public record AbrirCasoCommand(
    int IdPaciente,
    string? Episodio,
    string? Origen,
    Guid? Empleado) : IRequest<RespuestaEntity?>;

public class AbrirCasoHandler : IRequestHandler<AbrirCasoCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public AbrirCasoHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(AbrirCasoCommand c, CancellationToken ct)
        => _write.Casos.Post(c.IdPaciente, c.Episodio, c.Origen, c.Empleado);
}
