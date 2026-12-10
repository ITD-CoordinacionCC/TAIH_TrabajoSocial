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

    [HttpGet("paciente/{idPaciente:int}/citas")]                 // CU-35
    public async Task<IActionResult> Citas(int idPaciente)
        => Ok(JsonApi.Many("cita", await _mediator.Send(new ObtenerCitasQuery(idPaciente))));

    [HttpGet("paciente/{idPaciente:int}/programacion-quirurgica")] // CU-36
    public async Task<IActionResult> ProgramacionQuirurgica(int idPaciente)
    {
        var dto = await _mediator.Send(new ObtenerProgramacionQuirurgicaQuery(idPaciente));
        return dto is null ? NotFound() : Ok(JsonApi.One("programacionQuirurgica", dto));
    }
}
