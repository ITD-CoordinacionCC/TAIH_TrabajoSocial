using System;
using System.Collections.Generic;
using System.Dynamic;
using System.Threading;
using System.Threading.Tasks;
using MediatR;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Application.TrabajoSocial;

public interface IVerificacionesClinicas
{
    Task<CirugiaProgramada?> ConsultarCirugia(int paciente, string referencia, CancellationToken ct);
    Task<bool> VerificarBinomioYReceptor(int madre, int bebe, string receptor, CancellationToken ct);
}
