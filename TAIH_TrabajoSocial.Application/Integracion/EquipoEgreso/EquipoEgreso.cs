using MediatR;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Application;

// CU-18/CU-19 — solicitar equipo de egreso a Almacén y consultar su estado.

public record SolicitarEquipoCommand(SolicitudEquipoRequest Datos) : IRequest<SolicitudEquipoCreadaDto?>;

public class SolicitarEquipoHandler : IRequestHandler<SolicitarEquipoCommand, SolicitudEquipoCreadaDto?>
{
    private readonly IAlmacenClient _almacen;
    public SolicitarEquipoHandler(IAlmacenClient almacen) => _almacen = almacen;

    public Task<SolicitudEquipoCreadaDto?> Handle(SolicitarEquipoCommand c, CancellationToken ct)
        => _almacen.SolicitarEquipo(c.Datos);
}

public record ConsultarEstadoEquipoQuery(string Folio) : IRequest<EstadoEquipoDto?>;

public class ConsultarEstadoEquipoHandler : IRequestHandler<ConsultarEstadoEquipoQuery, EstadoEquipoDto?>
{
    private readonly IAlmacenClient _almacen;
    public ConsultarEstadoEquipoHandler(IAlmacenClient almacen) => _almacen = almacen;

    public Task<EstadoEquipoDto?> Handle(ConsultarEstadoEquipoQuery q, CancellationToken ct)
        => _almacen.ConsultarEquipo(q.Folio);
}
