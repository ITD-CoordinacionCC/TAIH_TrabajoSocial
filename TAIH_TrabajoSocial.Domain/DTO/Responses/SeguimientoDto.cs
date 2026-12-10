using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class SeguimientoDto
{
    public Guid Uuid { get; init; }
    public Guid? Caso { get; init; }
    public int? Paciente { get; init; }
    public DateTime Fecha { get; init; }
    public string? Tipo { get; init; }
    public string? Medio { get; init; }
    public string? Resultado { get; init; }
    public string? Pendientes { get; init; }
    public DateTime? ProximoContacto { get; init; }
    public string? RevisionCitas { get; init; }
}
