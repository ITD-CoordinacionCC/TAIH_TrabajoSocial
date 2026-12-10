using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class FiltroConsulta
{
    public Guid? Uuid { get; set; }
    public Guid? Caso { get; init; }
    [Range(1, int.MaxValue)] public int? Paciente { get; init; }
    [StringLength(60)] public string? CirugiaRef { get; init; }
    public DateTime? Desde { get; init; }
    public DateTime? Hasta { get; init; }
    [Range(0, int.MaxValue)] public int Offset { get; init; }
    [Range(1, 200)] public int Limite { get; init; } = 50;
}
