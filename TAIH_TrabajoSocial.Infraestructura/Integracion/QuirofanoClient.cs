using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.Integracion;

// Cliente hacia Quirófano. Usa el token de servicio que emite Seguridad (ITokenServicio),
// igual que ExpedienteClient -> un solo camino de auth para todo el grupo (RS256).
// Consulta el programa quirúrgico del día. Degrada a lista vacía si Quirófano no responde.
public class QuirofanoClient : IQuirofanoClient
{
    private static readonly JsonSerializerOptions Web = new(JsonSerializerDefaults.Web);
    private readonly HttpClient _http;
    private readonly ITokenServicio _token;

    public QuirofanoClient(HttpClient http, ITokenServicio token)
    {
        _http = http;
        _token = token;
    }

    public async Task<List<CirugiaDto>> ObtenerCirugias(string fecha)
    {
        try
        {
            var ruta = $"/api/externa/v1/cirugias?fecha={fecha}";
            var resp = await Pedir(ruta, _token.GenerarTokenServicio());
            // Quirófano aún no valida los tokens de Seguridad: mientras tanto publica el programa del día
            // sin token (QX_PROGRAMA_SIN_TOKEN), pero responde 401 si le llega uno que no reconoce.
            if (resp.StatusCode == System.Net.HttpStatusCode.Unauthorized) resp = await Pedir(ruta, null);
            if (!resp.IsSuccessStatusCode) return new();
            // Quirófano manda la lista DENTRO de attributes: { data: { type:"cirugias", attributes:[...] } }
            var sobre = await resp.Content.ReadFromJsonAsync<SobreUno<List<CirugiaDto>>>(Web);
            return sobre?.Data?.Attributes ?? new();
        }
        catch { return new(); }   // Quirófano no disponible
    }

    private async Task<HttpResponseMessage> Pedir(string ruta, string? token)
    {
        using var req = new HttpRequestMessage(HttpMethod.Get, ruta);
        if (!string.IsNullOrEmpty(token))
            req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", token);
        return await _http.SendAsync(req);
    }
}
