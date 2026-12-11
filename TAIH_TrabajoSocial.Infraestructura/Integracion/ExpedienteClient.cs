using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using TAIH_TrabajoSocial.Application;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Infraestructura.Integracion;

// Cliente hacia Expediente Clínico. BaseAddress se configura en DI (Externa:ExpedienteUrl).
// Si Expediente no responde, se degrada a null (el flujo decide qué hacer).
public class ExpedienteClient : IExpedienteClient
{
    private static readonly JsonSerializerOptions Web = new(JsonSerializerDefaults.Web);
    private readonly HttpClient _http;
    private readonly ITokenServicio _token;

    public ExpedienteClient(HttpClient http, ITokenServicio token)
    {
        _http = http;
        _token = token;
    }

    public async Task<ExpedientePacienteDto?> ObtenerPaciente(Guid pacienteUuid)
    {
        try
        {
            using var req = new HttpRequestMessage(HttpMethod.Get, $"/api/pacientes/{pacienteUuid}");
            var tk = _token.GenerarTokenServicio();
            if (!string.IsNullOrEmpty(tk))
                req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", tk);
            using var resp = await _http.SendAsync(req);
            if (!resp.IsSuccessStatusCode) return null;
            var sobre = await resp.Content.ReadFromJsonAsync<SobreUno<ExpedientePacienteDto>>(Web);
            return sobre?.Data?.Attributes;
        }
        catch { return null; }   // Expediente no disponible
    }

    public async Task<string?> EnviarNotaSocial(NotaSocialRequest nota)
    {
        try
        {
            // Expediente espera el sobre JSON:API con type "documentoAdjunto".
            var sobreReq = new SobreUno<NotaSocialRequest>
            {
                Data = new SobreData<NotaSocialRequest> { Type = "documentoAdjunto", Attributes = nota }
            };
            using var req = new HttpRequestMessage(HttpMethod.Post, "/api/documentos-adjuntos")
            {
                Content = JsonContent.Create(sobreReq, options: Web)
            };
            var tk = _token.GenerarTokenServicio();
            if (!string.IsNullOrEmpty(tk))
                req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", tk);
            using var resp = await _http.SendAsync(req);
            if (!resp.IsSuccessStatusCode) return null;
            var sobre = await resp.Content.ReadFromJsonAsync<SobreUno<DocumentoResp>>(Web);
            return sobre?.Data?.Attributes?.FolioDocumento;
        }
        catch { return null; }
    }

    // Expediente devuelve el folio como texto, ej. "EXP-2026-000017" (no es un Guid).
    private sealed class DocumentoResp { public string? FolioDocumento { get; set; } }
}
