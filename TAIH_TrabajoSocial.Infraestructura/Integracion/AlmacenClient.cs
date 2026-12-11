using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.Integracion;

// Cliente hacia Almacén (equipo de egreso). Contrato de Almacén: body/respuesta PLANOS (sin JSON:API).
// Token de servicio de Seguridad en Bearer. Degrada a null si Almacén no responde.
public class AlmacenClient : IAlmacenClient
{
    private static readonly JsonSerializerOptions Web = new(JsonSerializerDefaults.Web);
    private readonly HttpClient _http;
    private readonly ITokenServicio _token;

    public AlmacenClient(HttpClient http, ITokenServicio token)
    {
        _http = http;
        _token = token;
    }

    public async Task<SeguimientoEquipoDto?> SolicitarEquipo(SolicitudEquipoRequest req)
    {
        HttpResponseMessage resp;
        try
        {
            var msg = new HttpRequestMessage(HttpMethod.Post, "/api/solicitudes-equipo")
            {
                Content = JsonContent.Create(req, options: Web)   // plano, sin sobre
            };
            Autorizar(msg);
            resp = await _http.SendAsync(msg);
            msg.Dispose();
        }
        catch { return null; }   // Almacén no responde (red/timeout) -> degradar a null

        using (resp)
        {
            if (resp.IsSuccessStatusCode)
                return await resp.Content.ReadFromJsonAsync<SeguimientoEquipoDto>(Web);

            // 4xx/5xx CON cuerpo (409 folio duplicado, 400 validación, 401/403 auth):
            // propagar el motivo real para que el front lo muestre.
            var cuerpo = await resp.Content.ReadAsStringAsync();
            throw new AlmacenException((int)resp.StatusCode, cuerpo);
        }
    }

    public async Task<SeguimientoEquipoDto?> ConsultarEquipo(string folioSolicitud)
    {
        try
        {
            using var msg = new HttpRequestMessage(HttpMethod.Get, $"/api/solicitudes-equipo/{folioSolicitud}");
            Autorizar(msg);
            using var resp = await _http.SendAsync(msg);
            if (!resp.IsSuccessStatusCode) return null;
            return await resp.Content.ReadFromJsonAsync<SeguimientoEquipoDto>(Web);
        }
        catch { return null; }
    }

    private void Autorizar(HttpRequestMessage msg)
    {
        var tk = _token.GenerarTokenServicio();
        if (!string.IsNullOrEmpty(tk))
            msg.Headers.Authorization = new AuthenticationHeaderValue("Bearer", tk);
    }
}
