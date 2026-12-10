namespace TAIH_TrabajoSocial.Application;

// Objeto de parámetros común para los catálogos simples (nombre + descripción).
public record CatalogoCommand(string Nombre, string? Descripcion);
