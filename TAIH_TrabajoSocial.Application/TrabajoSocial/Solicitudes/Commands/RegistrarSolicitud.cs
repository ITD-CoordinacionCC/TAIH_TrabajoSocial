using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

public record RegistrarSolicitudCommand(
    int IdPaciente,
    string ModuloOrigen,
    string? Servicio,
    string? Motivo,
    string Prioridad,
    string? Solicitante,
    string? Ubicacion) : IRequest<RespuestaEntity?>;

public class RegistrarSolicitudHandler : IRequestHandler<RegistrarSolicitudCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public RegistrarSolicitudHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(RegistrarSolicitudCommand c, CancellationToken ct)
        => _write.Solicitudes.Post(c.IdPaciente, c.ModuloOrigen, c.Servicio, c.Motivo, c.Prioridad, c.Solicitante, c.Ubicacion);
}
