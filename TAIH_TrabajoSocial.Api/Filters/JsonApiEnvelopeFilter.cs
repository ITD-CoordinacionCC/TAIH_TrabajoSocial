using System.Collections;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;
using TAIH_TrabajoSocial.Domain;

namespace TAIH_TrabajoSocial.Api;

// Envuelve TODA respuesta con cuerpo en el formato JSON:API { data: { type, attributes } },
// de forma uniforme para los tres. Reusa JsonApi.One/Many.
// - Salta lo que YA viene envuelto (JsonApiResponse/JsonApiCollection → P1 y P3).
// - Salta ProblemDetails (errores estándar de validación) y respuestas sin cuerpo.
// - Envuelve lo crudo (los DTOs/resultados de P2) sin tocar sus controllers.
public sealed class JsonApiEnvelopeFilter : IResultFilter
{
    public void OnResultExecuting(ResultExecutingContext context)
    {
        if (context.Result is not ObjectResult obj || obj.Value is null) return;

        var value = obj.Value;
        var vt = value.GetType();

        // ¿ya está envuelto? (JsonApiResponse<> / JsonApiCollection<>)
        if (vt.IsGenericType)
        {
            var g = vt.GetGenericTypeDefinition();
            if (g == typeof(JsonApiResponse<>) || g == typeof(JsonApiCollection<>)) return;
        }
        if (value is ProblemDetails) return;

        // ¿es lista? (IEnumerable<T> y no string)
        var ienum = value is string ? null
            : vt.GetInterfaces().FirstOrDefault(i =>
                i.IsGenericType && i.GetGenericTypeDefinition() == typeof(IEnumerable<>));

        if (ienum is not null)
        {
            var elem = ienum.GetGenericArguments()[0];
            var many = typeof(JsonApi).GetMethod(nameof(JsonApi.Many))!.MakeGenericMethod(elem);
            obj.Value = many.Invoke(null, new object?[] { Tipo(elem), value });
        }
        else
        {
            var one = typeof(JsonApi).GetMethod(nameof(JsonApi.One))!.MakeGenericMethod(vt);
            obj.Value = one.Invoke(null, new object?[] { Tipo(vt), value });
        }
    }

    public void OnResultExecuted(ResultExecutedContext context) { }

    // Deriva el "type" a partir del nombre de la clase (quita sufijos y camelCasea).
    private static string Tipo(Type t)
    {
        var n = t.Name;
        if (n.Contains("AnonymousType")) return "respuesta";
        if (n.Contains("Resultado") || n.Contains("Respuesta")) return "respuesta";
        foreach (var s in new[] { "Entity", "Dto", "Externa", "External", "Response" })
            if (n.EndsWith(s) && n.Length > s.Length) { n = n[..^s.Length]; break; }
        return char.ToLowerInvariant(n[0]) + n[1..];
    }
}
