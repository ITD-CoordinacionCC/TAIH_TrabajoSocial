using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.Extensions.Configuration;

namespace TAIH_TrabajoSocial.Infraestructura.Integracion;

// Consulta Externa todavía no valida los tokens RS256 de Seguridad: firma los suyos (HS256) y los
// entrega en POST api/auth/token a una cuenta con rol SERVICIO. Si hay cuenta configurada
// (Externa:ConsultaExternaUsuario / ConsultaExternaContrasena) se usa ese token; si no, "" y el
// cliente manda el de Seguridad, que es lo que tocará cuando CE migre.
public class TokenConsultaExterna
{
    private readonly IConfiguration _cfg;
    private readonly SemaphoreSlim _candado = new(1, 1);
    private string _token = string.Empty;
    private DateTime _expira = DateTime.MinValue;

    public TokenConsultaExterna(IConfiguration cfg) => _cfg = cfg;

    // 'http' ya trae la URL base de Consulta Externa.
    public async Task<string> Obtener(HttpClient http)
    {
        var usuario = _cfg["Externa:ConsultaExternaUsuario"];
        var contrasena = _cfg["Externa:ConsultaExternaContrasena"];
        if (string.IsNullOrWhiteSpace(usuario) || string.IsNullOrWhiteSpace(contrasena)) return string.Empty;

        await _candado.WaitAsync();
        try
        {
            // CE limita las peticiones de token: se reutiliza hasta 60 s antes de que venza.
            if (_token.Length > 0 && DateTime.UtcNow < _expira.AddSeconds(-60)) return _token;

            using var resp = await http.PostAsJsonAsync("/api/auth/token", new { usuario, contrasena });
            if (!resp.IsSuccessStatusCode) return string.Empty;
            using var doc = JsonDocument.Parse(await resp.Content.ReadAsStringAsync());
            var a = doc.RootElement.GetProperty("data").GetProperty("attributes");
            _token = a.GetProperty("token").GetString() ?? string.Empty;
            _expira = a.GetProperty("expiraEn").GetDateTime().ToUniversalTime();
            return _token;
        }
        finally { _candado.Release(); }
    }
}
