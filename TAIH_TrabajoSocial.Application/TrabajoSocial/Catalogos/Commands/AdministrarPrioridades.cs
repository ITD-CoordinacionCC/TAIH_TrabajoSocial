using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-46: alta y edición de prioridades de atención.
public record RegistrarPrioridadCommand(string Nombre, string? Descripcion) : IRequest<RespuestaEntity?>;
public record ActualizarPrioridadCommand(string Nombre, string Descripcion) : IRequest<RespuestaEntity?>;

public class RegistrarPrioridadHandler : IRequestHandler<RegistrarPrioridadCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public RegistrarPrioridadHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(RegistrarPrioridadCommand c, CancellationToken ct)
    {
        if (!c.Nombre.TieneTexto()) return Respuestas.Invalida(MensajesValidacion.NombreRequerido);
        return _write.Catalogos.RegistrarPrioridad(new CatalogoCommand(c.Nombre, c.Descripcion));
    }
}

public class ActualizarPrioridadHandler : IRequestHandler<ActualizarPrioridadCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public ActualizarPrioridadHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(ActualizarPrioridadCommand c, CancellationToken ct)
    {
        if (!c.Descripcion.TieneTexto()) return Respuestas.Invalida(MensajesValidacion.DescripcionRequerida);
        return _write.Catalogos.ActualizarPrioridad(new CatalogoCommand(c.Nombre, c.Descripcion));
    }
}
