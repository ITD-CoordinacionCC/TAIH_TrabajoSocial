using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

public interface IRepositorioEscritura
{
    Task<ResultadoEscritura> Ejecutar(string procedimiento, object parametros, CancellationToken ct);
}
