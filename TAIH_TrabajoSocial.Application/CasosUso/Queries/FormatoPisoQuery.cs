using System;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

public sealed record FormatoPisoQuery(Guid Uuid) : IRequest<FormatoEgresoRnDto?>;

public sealed class FormatoPisoHandler(IRepositorioLectura repository)
    : IRequestHandler<FormatoPisoQuery, FormatoEgresoRnDto?>
{
    public async Task<FormatoEgresoRnDto?> Handle(FormatoPisoQuery r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.uuid = r.Uuid;
        var filas = await repository.Consultar<FormatoEgresoRnDto>("dbo.get_ts_formato_piso",
            (ExpandoObject)parametros, ct);
        return filas.Count == 0 ? null : filas[0];
    }
}
