using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class FormatoEgresoRnDto
{
    public Guid Uuid { get; init; }
    public Guid? Caso { get; init; }
    public int? Paciente { get; init; }
    public DateTime Fecha { get; init; }
    public int PacienteMadre { get; init; }
    public int? PacienteBebe { get; init; }
    public string? SolicitadoPor { get; init; }
    public string? QuienRecibe { get; init; }
    public string? Estado { get; init; }
    public bool Firmado { get; init; }
    public bool Autorizado { get; init; }
}
