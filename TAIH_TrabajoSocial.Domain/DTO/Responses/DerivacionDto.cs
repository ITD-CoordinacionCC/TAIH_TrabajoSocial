using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed class DerivacionDto
{
    public Guid Uuid { get; init; }
    public Guid? Caso { get; init; }
    public int? Paciente { get; init; }
    public DateTime Fecha { get; init; }
    public string? ModuloDestino { get; init; }
    public string? Motivo { get; init; }
    public string? Prioridad { get; init; }
    public string? Estado { get; init; }
    public string? Respuesta { get; init; }
    public bool? DestinoIntegrado { get; init; }
}
