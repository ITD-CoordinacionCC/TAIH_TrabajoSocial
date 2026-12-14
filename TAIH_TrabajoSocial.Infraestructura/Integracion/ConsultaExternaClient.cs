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
    private readonly TokenConsultaExterna? _tokenCe;

    public ConsultaExternaClient(HttpClient http, ITokenServicio token, TokenConsultaExterna? tokenCe = null)
    {
        _http = http;
        _token = token;
        _tokenCe = tokenCe;
    }

    public async Task<List<CitaDto>> ObtenerCitas(Guid pacienteUuid)
    {
        try
        {
            using var req = new HttpRequestMessage(HttpMethod.Get, $"/api/externa/v1/pacientes/{pacienteUuid}/citas");
            var tk = _tokenCe is null ? string.Empty : await _tokenCe.Obtener(_http);
            if (string.IsNullOrEmpty(tk)) tk = _token.GenerarTokenServicio();
            if (!string.IsNullOrEmpty(tk))
                req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", tk);
            using var resp = await _http.SendAsync(req);
            if (!resp.IsSuccessStatusCode) return new();
            using var doc = JsonDocument.Parse(await resp.Content.ReadAsStringAsync());
            return LeerCitas(doc.RootElement);
        }
        catch { return new(); }   // Consulta Externa no disponible
    }

    // El CE real (RespuestaLista<CitaPacienteResponse>) manda un ARREGLO de recursos:
    //   { data: [ { type:"cita", attributes:{ clave, fecha, horaInicio, especialidad, estado, asistio } } ] }
    // Se acepta también la forma anterior { data: { type, attributes:[...] } } por compatibilidad.
    internal static List<CitaDto> LeerCitas(JsonElement raiz)
    {
        var citas = new List<CitaDto>();
        if (!raiz.TryGetProperty("data", out var data)) return citas;

        IEnumerable<JsonElement> atributos = data.ValueKind switch
        {
            JsonValueKind.Array => data.EnumerateArray()
                .Select(r => r.TryGetProperty("attributes", out var a) ? a : r),
            JsonValueKind.Object when data.TryGetProperty("attributes", out var a) && a.ValueKind == JsonValueKind.Array
                => a.EnumerateArray(),
            _ => Enumerable.Empty<JsonElement>()
        };

        foreach (var a in atributos)
        {
            var cita = a.Deserialize<CitaDto>(Web) ?? new CitaDto();
            // CE separa fecha (yyyy-MM-dd) y horaInicio (HH:mm:ss): las juntamos.
            if (a.TryGetProperty("fecha", out var f) && f.ValueKind == JsonValueKind.String &&
                DateOnly.TryParse(f.GetString(), out var dia))
            {
                var hora = a.TryGetProperty("horaInicio", out var h) && h.ValueKind == JsonValueKind.String &&
                           TimeOnly.TryParse(h.GetString(), out var t) ? t : TimeOnly.MinValue;
                cita.Fecha = dia.ToDateTime(hora);
            }
            // Si CE no manda "asistio", lo derivamos del estado.
            if (!a.TryGetProperty("asistio", out _) && !string.IsNullOrWhiteSpace(cita.Estado))
                cita.Asistio = cita.Estado.Equals("ATENDIDA", StringComparison.OrdinalIgnoreCase);
            citas.Add(cita);
        }
        return citas;
    }
}
