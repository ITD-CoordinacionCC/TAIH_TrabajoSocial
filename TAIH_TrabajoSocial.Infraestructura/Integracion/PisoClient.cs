using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.Integracion;

// Cliente hacia Piso Hospitalario. Consulta la ubicación del paciente.
// Usa el token de servicio de Seguridad (ITokenServicio). Degrada a lista vacía si no responde.
public class PisoClient : IPisoClient
{
    private static readonly JsonSerializerOptions Web = new(JsonSerializerDefaults.Web);
    private readonly HttpClient _http;
    private readonly ITokenServicio _token;

    public PisoClient(HttpClient http, ITokenServicio token)
    {
        _http = http;
        _token = token;
    }

    public async Task<List<HospitalizacionDto>> ObtenerUbicacion(Guid pacienteUuid)
    {
        try
        {
            using var req = new HttpRequestMessage(HttpMethod.Get, $"/api/hospitalizaciones?pacienteUuid={pacienteUuid}");
            var tk = _token.GenerarTokenServicio();
            if (!string.IsNullOrEmpty(tk))
                req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", tk);
            using var resp = await _http.SendAsync(req);
            if (!resp.IsSuccessStatusCode) return new();
            // Piso manda la lista dentro de attributes: { data: { type:"hospitalizaciones", attributes:[...] } }
            var sobre = await resp.Content.ReadFromJsonAsync<SobreUno<List<HospitalizacionDto>>>(Web);
            return sobre?.Data?.Attributes ?? new();
        }
        catch { return new(); }   // Piso no disponible
    }
}
