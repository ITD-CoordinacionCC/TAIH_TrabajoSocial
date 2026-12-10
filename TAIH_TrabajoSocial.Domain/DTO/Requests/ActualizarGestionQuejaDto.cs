using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class ActualizarGestionQuejaDto
{
    [Required] public EstadoGestionQueja? Estado { get; init; }
    [StringLength(1000)] public string? Resolucion { get; init; }
    [Required] [StringLength(1000)] public string? Acciones { get; init; }
    [Required] [StringLength(500)] public string? Comunicacion { get; init; }
    [Required] public bool? Escalada { get; init; }
}
