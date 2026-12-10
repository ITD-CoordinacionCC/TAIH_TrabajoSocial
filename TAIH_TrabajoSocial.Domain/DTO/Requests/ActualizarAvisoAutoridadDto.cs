using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class ActualizarAvisoAutoridadDto
{
    [Required] [StringLength(500)] public string? Respuesta { get; init; }
}
