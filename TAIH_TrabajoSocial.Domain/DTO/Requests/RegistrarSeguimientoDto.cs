using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class RegistrarSeguimientoDto
{
    [Required] public TipoSeguimiento? Tipo { get; init; }
    [Required] [StringLength(40)] public string? Medio { get; init; }
    [Required] [StringLength(500)] public string? Resultado { get; init; }
    [StringLength(500)] public string? Pendientes { get; init; }
    public DateTime? ProximoContacto { get; init; }
    [StringLength(500)] public string? RevisionCitas { get; init; }
}
