using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class AvisoAutoridadDto
{
    public Guid Uuid { get; init; }
    public Guid? Caso { get; init; }
    public int? Paciente { get; init; }
    public DateTime Fecha { get; init; }
    public string? TipoCaso { get; init; }
    public string? Autoridad { get; init; }
    public DateTime? FechaHora { get; init; }
    public string? Medio { get; init; }
    public string? NumeroOficio { get; init; }
    public string? QuienRecibe { get; init; }
    public string? Respuesta { get; init; }
    public string? OficioRef { get; init; }
}
