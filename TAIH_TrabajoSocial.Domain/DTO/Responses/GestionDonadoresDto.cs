using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class GestionDonadoresDto
{
    public Guid Uuid { get; init; }
    public Guid? Caso { get; init; }
    public int? Paciente { get; init; }
    public DateTime Fecha { get; init; }
    public string? CirugiaRef { get; init; }
    public int? DonadoresRequeridos { get; init; }
    public DateTime? FechaLimite { get; init; }
    public string? Estado { get; init; }
    public int Aptos { get; init; }
    public bool Vencido { get; init; }
}
