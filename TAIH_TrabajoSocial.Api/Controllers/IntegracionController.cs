using MediatR;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api.Controllers;

// Integración: lo que CONSUMIMOS de otros módulos (hoy datos simulados).
[ApiController]
[Route("api/[controller]")]
public class IntegracionController : ControllerBase
{
    private readonly IMediator _mediator;
    public IntegracionController(IMediator mediator) => _mediator = mediator;

    [HttpGet("paciente/{idPaciente:int}")]                       // CU-32
    public async Task<IActionResult> DatosPaciente(int idPaciente)
    {
        var dto = await _mediator.Send(new ObtenerDatosPacienteQuery(idPaciente));
        return dto is null ? NotFound() : Ok(JsonApi.One("pacienteExterno", dto));
    }

    // CU-33 (info clínica) se retiró: Expediente acordó NO entregar datos clínicos a TS.

    [HttpGet("paciente/{pacienteUuid:guid}/citas")]              // CU-35 (Consulta Externa, consumo REAL)
    public async Task<IActionResult> Citas(Guid pacienteUuid)
        => Ok(JsonApi.Many("cita", await _mediator.Send(new ObtenerCitasQuery(pacienteUuid))));

    [HttpGet("paciente/{idPaciente:int}/programacion-quirurgica")] // CU-36
    public async Task<IActionResult> ProgramacionQuirurgica(int idPaciente)
    {
        var dto = await _mediator.Send(new ObtenerProgramacionQuirurgicaQuery(idPaciente));
        return dto is null ? NotFound() : Ok(JsonApi.One("programacionQuirurgica", dto));
    }

    [HttpGet("paciente/{pacienteUuid:guid}/ubicacion")]          // CU-03/CU-06 (Piso, consumo REAL)
    public async Task<IActionResult> Ubicacion(Guid pacienteUuid)
        => Ok(JsonApi.Many("hospitalizacion", await _mediator.Send(new ObtenerUbicacionPacienteQuery(pacienteUuid))));

    [HttpGet("paciente/{pacienteUuid:guid}/expediente")]         // CU-32 (Expediente Clínico, consumo REAL)
    public async Task<IActionResult> Expediente(Guid pacienteUuid)
    {
        var dto = await _mediator.Send(new ObtenerPacienteExpedienteQuery(pacienteUuid));
        return dto is null
            ? NotFound(new { mensaje = "El paciente no existe en Expediente Clínico o Expediente no respondió." })
            : Ok(JsonApi.One("pacienteExpediente", dto));
    }

    [HttpGet("cirugias")]                                        // CU-36 (Quirófano, consumo REAL)
    public async Task<IActionResult> Cirugias([FromQuery] DateOnly? fecha, [FromQuery] Guid? pacienteUuid)
    {
        var dia = fecha ?? DateOnly.FromDateTime(DateTime.Now);
        return Ok(JsonApi.Many("cirugia", await _mediator.Send(new ObtenerCirugiasDiaQuery(dia, pacienteUuid))));
    }
}
