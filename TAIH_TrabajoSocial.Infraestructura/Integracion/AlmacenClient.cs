using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.Integracion;

// Cliente hacia Almacén (equipo de egreso). Token de servicio de Seguridad.
// Rutas PROVISIONALES (ajustar cuando Almacén publique su contrato). Degrada a null.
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

    public async Task<SolicitudEquipoCreadaDto?> SolicitarEquipo(SolicitudEquipoRequest req)
    {
        try
        {
            var sobre = new SobreUno<SolicitudEquipoRequest>
            {
                Data = new SobreData<SolicitudEquipoRequest> { Type = "solicitudEquipo", Attributes = req }
            };
            using var msg = new HttpRequestMessage(HttpMethod.Post, "/api/externa/v1/solicitudes-equipo")
            {
                Content = JsonContent.Create(sobre, options: Web)
            };
            Autorizar(msg);
            using var resp = await _http.SendAsync(msg);
            if (!resp.IsSuccessStatusCode) return null;
            var r = await resp.Content.ReadFromJsonAsync<SobreUno<SolicitudEquipoCreadaDto>>(Web);
            return r?.Data?.Attributes;
        }
        catch { return null; }   // Almacén no disponible
    }

    public async Task<EstadoEquipoDto?> ConsultarEquipo(string folio)
    {
        try
        {
            using var msg = new HttpRequestMessage(HttpMethod.Get, $"/api/externa/v1/solicitudes-equipo/{folio}");
            Autorizar(msg);
            using var resp = await _http.SendAsync(msg);
            if (!resp.IsSuccessStatusCode) return null;
            var r = await resp.Content.ReadFromJsonAsync<SobreUno<EstadoEquipoDto>>(Web);
            return r?.Data?.Attributes;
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
