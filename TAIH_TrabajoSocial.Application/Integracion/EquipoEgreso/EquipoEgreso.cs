using System.Dynamic;
using MediatR;
using TAIH_TrabajoSocial.Application.TrabajoSocial;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-18/CU-19 — solicitar equipo de egreso a Almacén y consultar su seguimiento.

public record SolicitarEquipoCommand(SolicitudEquipoRequest Datos) : IRequest<SeguimientoEquipoDto?>;

public class SolicitarEquipoHandler : IRequestHandler<SolicitarEquipoCommand, SeguimientoEquipoDto?>
{
    private readonly IAlmacenClient _almacen;
    private readonly IRepositorioEscritura _repo;
    public SolicitarEquipoHandler(IAlmacenClient almacen, IRepositorioEscritura repo)
    {
        _almacen = almacen;
        _repo = repo;
    }

    public async Task<SeguimientoEquipoDto?> Handle(SolicitarEquipoCommand c, CancellationToken ct)
    {
        // Validaciones mínimas del contrato de Almacén.
        var d = c.Datos;
        if (string.IsNullOrWhiteSpace(d.FolioReferencia) || !d.FolioReferencia.StartsWith("TS-"))
            return null;
        if (d.Partidas is null || d.Partidas.Count == 0)
            return null;

        var seguimiento = await _almacen.SolicitarEquipo(d);

        // CU-18: si vino un caso y Almacén regresó folio, lo guardamos en el plan de egreso.
        if (d.Caso is Guid caso && !string.IsNullOrWhiteSpace(seguimiento?.FolioSolicitud))
        {
            dynamic p = new ExpandoObject();
            p.caso = caso;
            p.folio_solicitud = seguimiento!.FolioSolicitud;
            // Si el guardado falla no tumbamos la solicitud de equipo (ya quedó en Almacén).
            try { await _repo.Ejecutar("dbo.post_ts_plan_egreso_equipo", (ExpandoObject)p, ct); }
            catch { /* el folio se puede re-enlazar después; la solicitud a Almacén es lo crítico */ }
        }

        return seguimiento;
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
