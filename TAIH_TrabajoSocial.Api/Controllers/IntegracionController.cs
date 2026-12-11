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

    [HttpGet("paciente/{idPaciente:int}/clinica")]               // CU-33
    public async Task<IActionResult> InfoClinica(int idPaciente)
    {
        var dto = await _mediator.Send(new ObtenerInfoClinicaQuery(idPaciente));
        return dto is null ? NotFound() : Ok(JsonApi.One("infoClinica", dto));
    }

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
}
