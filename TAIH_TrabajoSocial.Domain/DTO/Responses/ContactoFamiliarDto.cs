using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class ContactoFamiliarDto
{
    public Guid Uuid { get; init; }
    public Guid? Caso { get; init; }
    public int? Paciente { get; init; }
    public DateTime Fecha { get; init; }
    public string? Medio { get; init; }
    public DateTime? FechaAccion { get; init; }
    public string? ResultadoContacto { get; init; }
    public string? FamiliarResponsable { get; init; }
    public string? DatosContacto { get; init; }
}
