using Microsoft.IdentityModel.Tokens;

namespace TAIH_TrabajoSocial.Api;

// Baja y cachea las llaves PÚBLICAS (JWKS) de Seguridad para validar JWT RS256.
// Se usa solo cuando configuramos Auth:JwksUrl (JWKS crudo, sin OIDC discovery).
// Refresca cada 10 min por si Seguridad rota llaves.
public sealed class JwksSeguridad
{
    private readonly string _url;
    private static readonly HttpClient _http = new();
    private readonly object _lock = new();
    private IList<SecurityKey>? _llaves;
    private DateTime _expira = DateTime.MinValue;

    public JwksSeguridad(string url) => _url = url;

    public IEnumerable<SecurityKey> Llaves()
    {
        lock (_lock)
        {
            if (_llaves is null || DateTime.UtcNow > _expira)
            {
                var json = _http.GetStringAsync(_url).GetAwaiter().GetResult();
                _llaves = new JsonWebKeySet(json).GetSigningKeys();
                _expira = DateTime.UtcNow.AddMinutes(10);
            }
            return _llaves;
        }
    }
}
