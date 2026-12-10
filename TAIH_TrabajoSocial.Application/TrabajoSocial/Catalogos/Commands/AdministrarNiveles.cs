using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-46: alta y edición de niveles socioeconómicos (solo clasificación, sin cuotas).
public record RegistrarNivelCommand(string Nombre, string? Descripcion) : IRequest<RespuestaEntity?>;
public record ActualizarNivelCommand(string Nombre, string Descripcion) : IRequest<RespuestaEntity?>;

public class RegistrarNivelHandler : IRequestHandler<RegistrarNivelCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public RegistrarNivelHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(RegistrarNivelCommand c, CancellationToken ct)
    {
        if (!c.Nombre.TieneTexto()) return Respuestas.Invalida(MensajesValidacion.NombreRequerido);
        return _write.Catalogos.RegistrarNivel(new CatalogoCommand(c.Nombre, c.Descripcion));
    }
}

public class ActualizarNivelHandler : IRequestHandler<ActualizarNivelCommand, RespuestaEntity?>
{
    private readonly IRepositoryWrite _write;
    public ActualizarNivelHandler(IRepositoryWrite write) => _write = write;

    public Task<RespuestaEntity?> Handle(ActualizarNivelCommand c, CancellationToken ct)
    {
        if (!c.Descripcion.TieneTexto()) return Respuestas.Invalida(MensajesValidacion.DescripcionRequerida);
        return _write.Catalogos.ActualizarNivel(new CatalogoCommand(c.Nombre, c.Descripcion));
    }
}
