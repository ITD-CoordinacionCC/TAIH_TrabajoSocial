using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class NotaSocialDto
{
    public Guid Uuid { get; init; }
    public Guid? Caso { get; init; }
    public int? Paciente { get; init; }
    public DateTime Fecha { get; init; }
    public string? Tipo { get; init; }
    public string? Contenido { get; init; }
    public string? Autor { get; init; }
    public string? EstadoSincronizacion { get; init; }
}
