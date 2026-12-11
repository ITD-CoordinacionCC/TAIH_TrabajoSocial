using System.Text.Json;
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

    // POST /api/equipo-egreso/form  —  versión PLANA para el formulario del front (una partida).
    // Convierte a SolicitudEquipoRequest y reusa el mismo flujo (CU-18 guarda el folio en el plan).
    [HttpPost("form")]
    public async Task<IActionResult> SolicitarForm([FromBody] EquipoEgresoFormDto f)
    {
        // Almacén EXIGE receptor e indicación clínica (no pueden ir null), además de folio/clave/cantidad.
        if (f is null || string.IsNullOrWhiteSpace(f.FolioReferencia) ||
            !f.FolioReferencia.StartsWith("TS-") || string.IsNullOrWhiteSpace(f.ClaveEquipo) || f.Cantidad < 1 ||
            string.IsNullOrWhiteSpace(f.ReceptorNombre) || string.IsNullOrWhiteSpace(f.ReceptorRelacion) ||
            string.IsNullOrWhiteSpace(f.IndicacionReferencia))
            return StatusCode(400, JsonApi.One(TipoRecurso.Respuesta,
                new RespuestaEntity { codigo = "400", mensaje = "Obligatorios: folioReferencia (TS-...), claveEquipo, cantidad (>=1), receptor (nombre y relación) e indicación clínica (referencia)" }));

        var req = new SolicitudEquipoRequest
        {
            FolioReferencia = f.FolioReferencia,
            Caso = f.Caso,
            PacienteUuid = f.PacienteUuid,
            FechaRequerida = f.FechaRequerida,
            Partidas = new List<PartidaEquipoDto> { new() { ClaveEquipo = f.ClaveEquipo, Cantidad = f.Cantidad } },
            // Almacén los pide SIEMPRE (no null).
            ReceptorPrevisto = new ReceptorDto { Nombre = f.ReceptorNombre, Relacion = f.ReceptorRelacion },
            IndicacionClinica = new IndicacionClinicaDto { Referencia = f.IndicacionReferencia, PersonalUuid = f.IndicacionPersonalUuid }
        };

        try
        {
            var r = await _mediator.Send(new SolicitarEquipoCommand(req));
            return r is null
                ? StatusCode(502, JsonApi.One(TipoRecurso.Respuesta,
                    new RespuestaEntity { codigo = "502", mensaje = "Almacén no respondió (revisa que su URL esté arriba)" }))
                : Ok(JsonApi.One("solicitudEquipo", r));
        }
        catch (AlmacenException ex)
        {
            // Almacén respondió un error con cuerpo: se lo mostramos tal cual al usuario.
            var mensaje = ex.Status switch
            {
                409 => "Almacén ya tiene una solicitud con ese folio de referencia. Usa un folioReferencia único.",
                400 => $"Almacén rechazó los datos: {Resumir(ex.Cuerpo)}",
                401 or 403 => "Almacén rechazó la autorización (token/area_id de Seguridad).",
                404 => "Almacén no encontró el recurso (revisa la clave de equipo o la URL).",
                _ => $"Almacén respondió {ex.Status}: {Resumir(ex.Cuerpo)}"
            };
            return StatusCode(ex.Status, JsonApi.One(TipoRecurso.Respuesta,
                new RespuestaEntity { codigo = ex.Status.ToString(), mensaje = mensaje }));
        }
    }

    // Extrae un mensaje legible del cuerpo de error de Almacén (mensaje / errors / detail / title).
    private static string Resumir(string? cuerpo)
    {
        if (string.IsNullOrWhiteSpace(cuerpo)) return "(sin detalle)";
        try
        {
            using var doc = JsonDocument.Parse(cuerpo);
            var root = doc.RootElement;
            if (root.TryGetProperty("mensaje", out var m)) return m.GetString() ?? cuerpo;
            if (root.TryGetProperty("errors", out var e) && e.ValueKind == JsonValueKind.Object)
            {
                var partes = new List<string>();
                foreach (var prop in e.EnumerateObject())
                    foreach (var val in prop.Value.EnumerateArray())
                        if (val.GetString() is string s) partes.Add(s);
                if (partes.Count > 0) return string.Join(" ", partes);
            }
            if (root.TryGetProperty("detail", out var d)) return d.GetString() ?? cuerpo;
            if (root.TryGetProperty("title", out var t)) return t.GetString() ?? cuerpo;
        }
        catch { /* no era JSON: devolvemos el texto crudo acotado */ }
        return cuerpo.Length > 300 ? cuerpo[..300] : cuerpo;
    }

    // GET /api/equipo-egreso/{folioSolicitud}
    [HttpGet("{folio}")]
    public async Task<IActionResult> Estado(string folio)
    {
        var dto = await _mediator.Send(new ConsultarEstadoEquipoQuery(folio));
        return dto is null ? NotFound() : Ok(JsonApi.One("solicitudEquipo", dto));
    }
}
