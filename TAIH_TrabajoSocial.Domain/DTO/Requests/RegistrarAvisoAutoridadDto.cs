using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class RegistrarAvisoAutoridadDto
{
    [Required] [StringLength(80)] public string? TipoCaso { get; init; }
    [Required] [StringLength(120)] public string? Autoridad { get; init; }
    [Required] public DateTime? FechaHora { get; init; }
    [Required] [StringLength(60)] public string? Medio { get; init; }
    [Required] [StringLength(60)] public string? NumeroOficio { get; init; }
    [Required] [StringLength(200)] public string? QuienRecibe { get; init; }
    [Required] [StringLength(200)] public string? OficioRef { get; init; }
}
