using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public record RegistrarDerechohabienciaCommand(
    int IdPaciente,
    string Institucion,
    string? NumeroAfiliacion,
    EstadoDerechohabiencia Estado,
    Guid? Empleado) : IRequest<RespuestaEntity?>;

public class RegistrarDerechohabienciaHandler : IRequestHandler<RegistrarDerechohabienciaCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public RegistrarDerechohabienciaHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(RegistrarDerechohabienciaCommand c, CancellationToken ct)
        => _write.Derechohabiencia.Post(c.IdPaciente, c.Institucion, c.NumeroAfiliacion, c.Estado.ToString(), c.Empleado);
}
