using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class QuejaDto
{
    public Guid Uuid { get; init; }
    public Guid? Caso { get; init; }
    public int? Paciente { get; init; }
    public DateTime Fecha { get; init; }
    public string? TipoIncidente { get; init; }
    public string? AreaInvolucrada { get; init; }
    public string? Involucrados { get; init; }
    public bool Anonima { get; init; }
    public DateTime? FechaIncidente { get; init; }
    public string? Estado { get; init; }
    public string? Resolucion { get; init; }
    public string? Acciones { get; init; }
    public string? Comunicacion { get; init; }
    public bool? Escalada { get; init; }
    public DateTime? FechaCierre { get; init; }
}
