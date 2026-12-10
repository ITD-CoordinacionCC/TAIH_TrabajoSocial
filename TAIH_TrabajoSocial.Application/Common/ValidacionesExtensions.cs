using System.Text.RegularExpressions;

namespace TAIH_TrabajoSocial.Application;

// Validaciones reutilizables (regex y enums) para los handlers.
public static partial class ValidacionesExtensions
{
    // CURP: 4 letras, fecha AAMMDD, sexo H/M, 5 letras (estado y consonantes), homoclave y dígito.
    [GeneratedRegex(@"^[A-Z]{4}\d{6}[HM][A-Z]{5}[A-Z0-9]\d$")]
    private static partial Regex CurpRegex();

    public static bool TieneTexto(this string? valor) => !string.IsNullOrWhiteSpace(valor);

    // La CURP es opcional: si viene, debe tener formato válido.
    public static bool EsCurpValida(this string? curp) => curp is null || CurpRegex().IsMatch(curp);

    // Convierte el texto a un valor del enum ignorando mayúsculas; rechaza números ("1").
    public static bool TryEnum<TEnum>(this string? valor, out TEnum resultado) where TEnum : struct, Enum
    {
        resultado = default;
        return valor.TieneTexto()
            && !valor!.Any(char.IsDigit)
            && Enum.TryParse(valor, true, out resultado);
    }

    // AltaProgramada -> altaProgramada (formato que guardan los SP de eventos).
    public static string ACamelCase(this string valor)
        => string.Concat(char.ToLowerInvariant(valor[0]).ToString(), valor[1..]);

    public static bool RangoValido(this DateTime inicio, DateTime fin) => fin >= inicio;
}
