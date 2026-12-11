using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.Integracion;

// Cliente hacia Consulta Externa. Consulta las citas del paciente (CU-35).
// Usa el token de servicio de Seguridad. Degrada a lista vacía si no responde.
// CE puede mandar "estado" y/o "asistio"; si viene estado derivamos asistio (ATENDIDA => true).
public class ConsultaExternaClient : IConsultaExternaClient
{
    private static readonly JsonSerializerOptions Web = new(JsonSerializerDefaults.Web);
    private readonly HttpClient _http;
    private readonly ITokenServicio _token;

    public ConsultaExternaClient(HttpClient http, ITokenServicio token)
    {
        _http = http;
        _token = token;
    }

    public async Task<List<CitaDto>> ObtenerCitas(Guid pacienteUuid)
    {
        try
        {
            using var req = new HttpRequestMessage(HttpMethod.Get, $"/api/externa/v1/pacientes/{pacienteUuid}/citas");
            var tk = _token.GenerarTokenServicio();
            if (!string.IsNullOrEmpty(tk))
                req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", tk);
            using var resp = await _http.SendAsync(req);
            if (!resp.IsSuccessStatusCode) return new();
            // CE manda la lista dentro de attributes: { data: { type:"cita", attributes:[...] } }
            var sobre = await resp.Content.ReadFromJsonAsync<SobreUno<List<CitaDto>>>(Web);
            var citas = sobre?.Data?.Attributes ?? new();
            foreach (var c in citas)
                if (!string.IsNullOrWhiteSpace(c.Estado))
                    c.Asistio = c.Estado.Equals("ATENDIDA", StringComparison.OrdinalIgnoreCase);
            return citas;
        }
        catch { return new(); }   // Consulta Externa no disponible
    }
}
