using System;
using System.ComponentModel.DataAnnotations;

namespace TAIH_TrabajoSocial.Domain.TrabajoSocial;

public sealed record EventoTrabajoSocial(Guid Uuid, string Tipo, string Datos, Guid Arrendamiento);
