using System.Text.Json;
using Microsoft.Extensions.Configuration;
using TAIH_TrabajoSocial.Application;

namespace TAIH_TrabajoSocial.Infraestructura.Integracion;

// Token de servicio para que TS llame a otros módulos (Expediente).
// Esquema NUEVO de Seguridad (RS256): ya NO auto-firmamos (no tenemos la llave privada
// de Seguridad). Pedimos un token por client-credentials al endpoint de Seguridad
// (Auth:TokenUrl + ClientId + ClientSecret) y lo cacheamos hasta que expira.
// Mientras no tengamos esos datos, regresamos "" (sin token) y el cliente llama sin bearer
// -> los endpoints abiertos funcionan igual; los que exijan token darán 401 (esperado).
public class TokenServicio : ITokenServicio
{
    private readonly IConfiguration _cfg;
    private static readonly HttpClient _http = new();
    private readonly object _lock = new();
    private string _token = string.Empty;
    private DateTime _expira = DateTime.MinValue;

    public TokenServicio(IConfiguration cfg) => _cfg = cfg;

    public string GenerarTokenServicio()
    {
        var auth = _cfg.GetSection("Auth");

        // Token MANUAL de pruebas: cuando Seguridad aún no tiene servidor de tokens,
        // otros módulos (Expediente) nos pasan un token de servicio ya firmado.
        // Si está configurado en Auth:TokenManual lo usamos tal cual (tiene prioridad).
        var manual = auth["TokenManual"];
        if (!string.IsNullOrWhiteSpace(manual))
            return manual.Trim();

        var tokenUrl = auth["TokenUrl"];
        var clientId = auth["ClientId"];
        var secret   = auth["ClientSecret"];

        // Sin configuración de Seguridad todavía -> sin token.
        if (string.IsNullOrWhiteSpace(tokenUrl) ||
            string.IsNullOrWhiteSpace(clientId) ||
            string.IsNullOrWhiteSpace(secret))
            return string.Empty;

        lock (_lock)
        {
            // Reusar el token cacheado hasta 60s antes de que expire.
            if (!string.IsNullOrEmpty(_token) && DateTime.UtcNow < _expira.AddSeconds(-60))
                return _token;

            try
            {
                // Client-credentials estándar OAuth2. TODO: confirmar el shape exacto con Seguridad.
                using var cuerpo = new FormUrlEncodedContent(new[]
                {
                    new KeyValuePair<string, string>("grant_type", "client_credentials"),
                    new KeyValuePair<string, string>("client_id", clientId),
                    new KeyValuePair<string, string>("client_secret", secret)
                });
                using var resp = _http.PostAsync(tokenUrl, cuerpo).GetAwaiter().GetResult();
                if (!resp.IsSuccessStatusCode) return string.Empty;

                var json = resp.Content.ReadAsStringAsync().GetAwaiter().GetResult();
                using var doc = JsonDocument.Parse(json);
                var root = doc.RootElement;
                _token = root.GetProperty("access_token").GetString() ?? string.Empty;
                var segs = root.TryGetProperty("expires_in", out var e) ? e.GetInt32() : 3600;
                _expira = DateTime.UtcNow.AddSeconds(segs);
                return _token;
            }
            catch { return string.Empty; }   // Seguridad no disponible / shape distinto
        }
    }
}
