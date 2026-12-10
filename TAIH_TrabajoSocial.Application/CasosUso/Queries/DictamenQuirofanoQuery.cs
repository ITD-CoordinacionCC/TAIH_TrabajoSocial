using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

public sealed record DictamenQuirofanoQuery(int Paciente, string CirugiaRef) : IRequest<ValidacionPrequirurgicaDto?>;

public sealed class DictamenQuirofanoHandler(IRepositorioLectura repository)
    : IRequestHandler<DictamenQuirofanoQuery, ValidacionPrequirurgicaDto?>
{
    public async Task<ValidacionPrequirurgicaDto?> Handle(DictamenQuirofanoQuery r, CancellationToken ct)
    {
        dynamic parametros = new ExpandoObject();
        parametros.paciente = r.Paciente;
        parametros.cirugia_ref = r.CirugiaRef;
        var filas = await repository.Consultar<ValidacionPrequirurgicaDto>("dbo.get_ts_dictamen_quirofano",
            (ExpandoObject)parametros, ct);
        return filas.Count == 0 ? null : filas[0];
    }
}
