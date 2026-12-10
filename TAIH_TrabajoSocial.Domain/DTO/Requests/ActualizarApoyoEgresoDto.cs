using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class ActualizarApoyoEgresoDto
{
    [Required] public EstadoApoyo? Estado { get; init; }
    [StringLength(500)] public string? Pendientes { get; init; }
}
