using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.Integracion;

// STUB de integración: devuelve datos SIMULADOS para poder probar en Swagger.
// TODO (cuando los otros módulos expongan API REST): inyectar HttpClient y
// reemplazar cada método por la llamada real. Los handlers NO cambian, solo
// esta clase -> eso es lo que compra Clean Architecture (depender de la interfaz).
public class IntegracionExterna : IIntegracionExterna
{
    // CU-32 — Expediente Clínico
    public Task<PacienteExternoDto?> ObtenerDatosPaciente(int idPaciente)
    {
        // TODO: GET {expediente}/pacientes/{idPaciente}
        PacienteExternoDto? dto = new()
        {
            IdPaciente = idPaciente,
            Nombre = $"(simulado) Paciente {idPaciente}",
            Curp = "XXXX000000XXXXXX01",
            Contacto = "55-0000-0000"
        };
        return Task.FromResult(dto);
    }

    // CU-33 — Expediente Clínico (info clínica mínima)
    public Task<InfoClinicaDto?> ObtenerInfoClinica(int idPaciente)
    {
        // TODO: GET {expediente}/pacientes/{idPaciente}/clinica
        InfoClinicaDto? dto = new()
        {
            IdPaciente = idPaciente,
            Diagnostico = "(simulado) Dx pendiente",
            Pronostico = "Reservado",
            TratamientoFuturo = "Control ambulatorio",
            Discapacidad = false
        };
        return Task.FromResult(dto);
    }

    // CU-35 — Consulta Externa
    public Task<List<CitaDto>> ObtenerCitas(int idPaciente)
    {
        // TODO: GET {consulta-externa}/pacientes/{idPaciente}/citas
        var citas = new List<CitaDto>
        {
            new() { IdPaciente = idPaciente, Fecha = DateTime.UtcNow.AddDays(7),
                    Especialidad = "(simulado) Medicina Interna", Asistio = false }
        };
        return Task.FromResult(citas);
    }

    // CU-36 — Quirófano
    public Task<ProgramacionQuirurgicaDto?> ObtenerProgramacionQuirurgica(int idPaciente)
    {
        // TODO: GET {quirofano}/pacientes/{idPaciente}/programacion
        ProgramacionQuirurgicaDto? dto = new()
        {
            IdPaciente = idPaciente,
            Fecha = DateTime.UtcNow.AddDays(3),
            Procedimiento = "(simulado) Procedimiento programado",
            Requisitos = "Ayuno 8h"
        };
        return Task.FromResult(dto);
    }
}
