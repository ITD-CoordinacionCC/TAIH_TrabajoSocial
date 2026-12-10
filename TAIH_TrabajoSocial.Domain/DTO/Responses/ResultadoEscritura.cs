using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed record ResultadoEscritura(string Codigo, string Mensaje, Guid Uuid);
