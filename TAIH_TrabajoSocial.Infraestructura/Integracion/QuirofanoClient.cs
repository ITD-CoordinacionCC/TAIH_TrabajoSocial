using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.Extensions.Logging;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.Integracion;

// Cliente hacia Quirófano. Usa el token de servicio que emite Seguridad (ITokenServicio),
// igual que ExpedienteClient -> un solo camino de auth para todo el grupo (RS256).
// Quirófano no da tokens propios: solo acepta los de Seguridad con rol SERVICIO y módulo TS.
// Degrada a lista vacía si Quirófano no responde, y deja el motivo en la bitácora.
public class QuirofanoClient : IQuirofanoClient
{
    private static readonly JsonSerializerOptions Web = new(JsonSerializerDefaults.Web);
    private readonly HttpClient _http;
    private readonly ITokenServicio _token;
    private readonly ILogger<QuirofanoClient> _log;

    public QuirofanoClient(HttpClient http, ITokenServicio token, ILogger<QuirofanoClient> log)
    {
        _http = http;
        _token = token;
        _log = log;
    }

    public async Task<List<CirugiaDto>> ObtenerCirugias(string fecha)
    {
        try
        {
            using var req = new HttpRequestMessage(HttpMethod.Get, $"/api/externa/v1/cirugias?fecha={fecha}");
            var tk = _token.GenerarTokenServicio();
            if (!string.IsNullOrEmpty(tk))
                req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", tk);
            using var resp = await _http.SendAsync(req);
            if (!resp.IsSuccessStatusCode)
            {
                _log.LogWarning("Quirófano respondió {Estado} al pedir las cirugías (con token de Seguridad: {ConToken})",
                    (int)resp.StatusCode, !string.IsNullOrEmpty(tk));
                return new();
            }
            // Quirófano manda la lista DENTRO de attributes: { data: { type:"cirugias", attributes:[...] } }
            var sobre = await resp.Content.ReadFromJsonAsync<SobreUno<List<CirugiaDto>>>(Web);
            return sobre?.Data?.Attributes ?? new();
        }
        catch (Exception ex)   // Quirófano no disponible
        {
            _log.LogWarning(ex, "No se pudo consultar Quirófano");
            return new();
        }
    }
}
