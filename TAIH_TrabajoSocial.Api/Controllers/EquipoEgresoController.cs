using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

// CU-18/CU-19: TS solicita equipo de egreso a Almacén y consulta su seguimiento.
// Body plano (el contrato de Almacén no usa envoltura JSON:API).
[ApiController]
[Route("api/equipo-egreso")]
public class EquipoEgresoController : ControllerBase
{
    private readonly IMediator _mediator;
    public EquipoEgresoController(IMediator mediator) => _mediator = mediator;

    // POST /api/equipo-egreso  (folioReferencia "TS-...", partidas con claveEquipo+cantidad)
    [HttpPost]
    public async Task<IActionResult> Solicitar([FromBody] SolicitudEquipoRequest datos)
    {
        if (datos is null || string.IsNullOrWhiteSpace(datos.FolioReferencia) ||
            !datos.FolioReferencia.StartsWith("TS-") || datos.Partidas.Count == 0)
            return StatusCode(400, JsonApi.One(TipoRecurso.Respuesta,
                new RespuestaEntity { codigo = "400", mensaje = "folioReferencia (TS-...) y al menos una partida son obligatorios" }));

        var r = await _mediator.Send(new SolicitarEquipoCommand(datos));
        return r is null
            ? StatusCode(502, JsonApi.One(TipoRecurso.Respuesta,
                new RespuestaEntity { codigo = "502", mensaje = "Almacén no disponible o rechazó la solicitud" }))
            : Ok(JsonApi.One("solicitudEquipo", r));
    }

    // GET /api/equipo-egreso/{folioSolicitud}
    [HttpGet("{folio}")]
    public async Task<IActionResult> Estado(string folio)
    {
        var dto = await _mediator.Send(new ConsultarEstadoEquipoQuery(folio));
        return dto is null ? NotFound() : Ok(JsonApi.One("solicitudEquipo", dto));
    }
}
