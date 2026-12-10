using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class IntervencionCrisisDto
{
    public Guid Uuid { get; init; }
    public Guid? Caso { get; init; }
    public int? Paciente { get; init; }
    public DateTime Fecha { get; init; }
    public string? Situacion { get; init; }
    public string? Involucrados { get; init; }
    public string? Acompanamiento { get; init; }
    public string? Acuerdos { get; init; }
    public DateTime? ProximoContacto { get; init; }
}
