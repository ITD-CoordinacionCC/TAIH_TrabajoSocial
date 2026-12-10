using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// Consulta Externa ENV-002 — recibir canalización (crea una solicitud, devuelve folio).
public record RegistrarCanalizacionCommand(CanalizacionRequest Datos) : IRequest<RespuestaEntity?>;

public class RegistrarCanalizacionHandler : IRequestHandler<RegistrarCanalizacionCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public RegistrarCanalizacionHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(RegistrarCanalizacionCommand c, CancellationToken ct)
        => _write.Solicitudes.PostCanalizacion(c.Datos.ClavePaciente, c.Datos.ServicioOrigen,
                                               c.Datos.Motivo, c.Datos.Prioridad);
}
