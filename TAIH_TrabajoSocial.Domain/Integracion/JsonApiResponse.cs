namespace TAIH_TrabajoSocial.Domain;

// Envoltorio estilo JSON:API { "data": { "type", "attributes" } } para servicios expuestos.
// Genérico: sirve para cualquier DTO (personal, identidad, etc.).
public class JsonApiResponse<T>
{
    public JsonApiData<T> Data { get; set; } = new();
}

public class JsonApiData<T>
{
    public string Type { get; set; } = string.Empty;
    public T? Attributes { get; set; }
}
