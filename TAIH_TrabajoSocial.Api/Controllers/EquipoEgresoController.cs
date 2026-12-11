using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

// CU-18/CU-19: solicitar equipo de egreso a Almacén y consultar su estado (PROVISIONAL).
[ApiController]
[Route("api/equipo-egreso")]
public class EquipoEgresoController : ControllerBase
{
    private readonly IMediator _mediator;
    public EquipoEgresoController(IMediator mediator) => _mediator = mediator;

    // POST /api/equipo-egreso  { data: { type:"solicitudEquipo", attributes:{...} } }
    [HttpPost]
    public async Task<IActionResult> Solicitar([FromBody] SobreUno<SolicitudEquipoRequest> sobre)
    {
        var datos = sobre?.Data?.Attributes;
        if (datos is null)
            return StatusCode(400, JsonApi.One(TipoRecurso.Respuesta,
                new RespuestaEntity { codigo = "400", mensaje = "Cuerpo inválido (se espera data.attributes)" }));

        var r = await _mediator.Send(new SolicitarEquipoCommand(datos));
        return r is null
            ? StatusCode(502, JsonApi.One(TipoRecurso.Respuesta,
                new RespuestaEntity { codigo = "502", mensaje = "Almacén no disponible" }))
            : Ok(JsonApi.One("solicitudEquipo", r));
    }

    // GET /api/equipo-egreso/{folio}
    [HttpGet("{folio}")]
    public async Task<IActionResult> Estado(string folio)
    {
        var dto = await _mediator.Send(new ConsultarEstadoEquipoQuery(folio));
        return dto is null ? NotFound() : Ok(JsonApi.One("solicitudEquipo", dto));
    }
}
