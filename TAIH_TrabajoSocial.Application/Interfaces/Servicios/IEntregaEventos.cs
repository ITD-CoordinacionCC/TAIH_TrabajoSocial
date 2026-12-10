using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

public interface IEntregaEventos
{
    // Confirmar después de entregar. El receptor deduplica por Uuid.
    Task Entregar(EventoTrabajoSocial evento, CancellationToken ct);
}
