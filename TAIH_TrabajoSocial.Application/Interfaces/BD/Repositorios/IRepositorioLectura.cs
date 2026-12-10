using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

public interface IRepositorioLectura
{
    Task<IReadOnlyList<T>> Consultar<T>(string procedimiento, object parametros, CancellationToken ct);
}
