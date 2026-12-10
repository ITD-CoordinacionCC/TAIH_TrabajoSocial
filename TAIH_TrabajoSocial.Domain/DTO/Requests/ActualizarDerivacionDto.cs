using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class ActualizarDerivacionDto
{
    [Required] public EstadoDerivacion? Estado { get; init; }
    [Required] [StringLength(500)] public string? Respuesta { get; init; }
}
