using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

// Piso Hospitalario (y otros módulos): solicitudes de intervención a Trabajo Social.
// POST crea (idempotente por folioReferencia); GET consulta el estado por nuestro folio.
[ApiController]
[Route("api/solicitudes-intervencion")]
public class SolicitudesIntervencionController : ControllerBase
{
    private readonly IMediator _mediator;
    public SolicitudesIntervencionController(IMediator mediator) => _mediator = mediator;

    // POST /api/solicitudes-intervencion   { data: { type, attributes: {...} } }
    //  201 creada · 200 ya existía (mismo folioReferencia) · 400 inválida
    [HttpPost]
    public async Task<IActionResult> Post([FromBody] SobreUno<SolicitudIntervencionRequest> sobre)
    {
        var datos = sobre?.Data?.Attributes;
        if (datos is null)
            return StatusCode(400, JsonApi.One(TipoRecurso.Respuesta,
                new RespuestaEntity { codigo = "400", mensaje = "Cuerpo inválido (se espera data.attributes)" }));

        var r = await _mediator.Send(new RegistrarSolicitudIntervencionCommand(datos));
        var status = int.TryParse(r?.Codigo, out var c) ? c : 500;

        if (status != 200 && status != 201)
            return StatusCode(status, JsonApi.One(TipoRecurso.Respuesta,
                new RespuestaEntity { codigo = r?.Codigo, mensaje = r?.Mensaje }));

        return StatusCode(status, JsonApi.One(TipoRecurso.SolicitudIntervencion,
            new SolicitudIntervencionCreadaDto { FolioSolicitud = r!.FolioSolicitud, Estado = r.Estado }));
    }

    // GET /api/solicitudes-intervencion/{folioSolicitud}  -> 404 si no existe
    [HttpGet("{folio}")]
    public async Task<IActionResult> Get(string folio)
    {
        var e = await _mediator.Send(new ObtenerSolicitudIntervencionQuery(folio));
        if (e is null) return NotFound();

        var dto = new SolicitudIntervencionEstadoDto
        {
            FolioSolicitud = e.FolioSolicitud,
            Estado = e.Estado,
            TrabajadorSocialUuid = e.TrabajadorSocialUuid,
            Observaciones = e.Observaciones,
            FechaAtencion = e.FechaAtencion
        };
        return Ok(JsonApi.One(TipoRecurso.SolicitudIntervencion, dto));
    }
}
