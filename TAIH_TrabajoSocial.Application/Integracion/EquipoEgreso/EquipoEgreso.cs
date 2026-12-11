using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-18/CU-19 — solicitar equipo de egreso a Almacén y consultar su seguimiento.

public record SolicitarEquipoCommand(SolicitudEquipoRequest Datos) : IRequest<SeguimientoEquipoDto?>;

public class SolicitarEquipoHandler : IRequestHandler<SolicitarEquipoCommand, SeguimientoEquipoDto?>
{
    private readonly IAlmacenClient _almacen;
    public SolicitarEquipoHandler(IAlmacenClient almacen) => _almacen = almacen;

    public Task<SeguimientoEquipoDto?> Handle(SolicitarEquipoCommand c, CancellationToken ct)
    {
        // Validaciones mínimas del contrato de Almacén.
        var d = c.Datos;
        if (string.IsNullOrWhiteSpace(d.FolioReferencia) || !d.FolioReferencia.StartsWith("TS-"))
            return Task.FromResult<SeguimientoEquipoDto?>(null);
        if (d.Partidas is null || d.Partidas.Count == 0)
            return Task.FromResult<SeguimientoEquipoDto?>(null);
        return _almacen.SolicitarEquipo(d);
    }
}

public record ConsultarEstadoEquipoQuery(string Folio) : IRequest<SeguimientoEquipoDto?>;

public class ConsultarEstadoEquipoHandler : IRequestHandler<ConsultarEstadoEquipoQuery, SeguimientoEquipoDto?>
{
    private readonly IAlmacenClient _almacen;
    public ConsultarEstadoEquipoHandler(IAlmacenClient almacen) => _almacen = almacen;

    public Task<SeguimientoEquipoDto?> Handle(ConsultarEstadoEquipoQuery q, CancellationToken ct)
        => _almacen.ConsultarEquipo(q.Folio);
}
