namespace TAIH_TrabajoSocial.Domain;

// Envoltorio estilo JSON:API para TODA la API.
//   un registro  -> { "data":  { "type", "attributes" } }
//   una lista    -> { "data": [ { "type", "attributes" }, ... ] }
public class JsonApiResponse<T>
{
    public JsonApiData<T> Data { get; set; } = new();
}

public class JsonApiCollection<T>
{
    public List<JsonApiData<T>> Data { get; set; } = new();
}

public class JsonApiData<T>
{
    public string Type { get; set; } = string.Empty;
    public T? Attributes { get; set; }
}

// Helper para que los controllers queden de una línea.
public static class JsonApi
{
    public static JsonApiResponse<T> One<T>(string type, T? attributes)
        => new() { Data = new JsonApiData<T> { Type = type, Attributes = attributes } };

    public static JsonApiCollection<T> Many<T>(string type, IEnumerable<T> items)
        => new() { Data = items.Select(a => new JsonApiData<T> { Type = type, Attributes = a }).ToList() };
}
