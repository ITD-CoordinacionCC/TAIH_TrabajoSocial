using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.Extensions.Configuration;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.Integracion;

// Cliente hacia Quirófano. Pide token a su /api/auth/token (client_id/secret de config)
// y consulta el programa quirúrgico del día. Degrada a lista vacía si no responde.
public class QuirofanoClient : IQuirofanoClient
{
    private static readonly JsonSerializerOptions Web = new(JsonSerializerDefaults.Web);
    private readonly HttpClient _http;
    private readonly IConfiguration _cfg;

    public QuirofanoClient(HttpClient http, IConfiguration cfg)
    {
        _http = http;
        _cfg = cfg;
    }

    public async Task<List<CirugiaDto>> ObtenerCirugias(string fecha)
    {
        try
        {
            var token = await ObtenerToken();
            if (token is null) return new();
            using var req = new HttpRequestMessage(HttpMethod.Get, $"/api/externa/v1/cirugias?fecha={fecha}");
            req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", token);
            using var resp = await _http.SendAsync(req);
            if (!resp.IsSuccessStatusCode) return new();
            // Quirófano manda la lista DENTRO de attributes: { data: { type:"cirugias", attributes:[...] } }
            var sobre = await resp.Content.ReadFromJsonAsync<SobreUno<List<CirugiaDto>>>(Web);
            return sobre?.Data?.Attributes ?? new();
        }
        catch { return new(); }
    }

    private async Task<string?> ObtenerToken()
    {
        try
        {
            var ext = _cfg.GetSection("Externa");
            var form = new FormUrlEncodedContent(new Dictionary<string, string>
            {
                ["client_id"] = ext["QuirofanoClientId"] ?? string.Empty,
                ["client_secret"] = ext["QuirofanoClientSecret"] ?? string.Empty
            });
            using var resp = await _http.PostAsync("/api/auth/token", form);
            if (!resp.IsSuccessStatusCode) return null;
            var sobre = await resp.Content.ReadFromJsonAsync<SobreUno<TokenResp>>(Web);
            return sobre?.Data?.Attributes?.AccessToken;
        }
        catch { return null; }
    }

    private sealed class TokenResp { public string? AccessToken { get; set; } }
}
