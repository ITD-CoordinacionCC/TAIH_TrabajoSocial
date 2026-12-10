using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class ActualizarTramiteDto
{
    [Required] public EstadoTramite? Estado { get; init; }
    [Required] [StringLength(500)] public string? Avance { get; init; }
}
