using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.Json;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Mvc;
using TAIH_TrabajoSocial.Application.TrabajoSocial;
using TAIH_TrabajoSocial.Domain.TrabajoSocial;

namespace TAIH_TrabajoSocial.Api.TrabajoSocial;

public sealed partial class TrabajoSocialController
{
    // CU-31
    [HttpGet("informes/{uuid:guid}/pdf")]
    public async Task<IActionResult> InformePdf(Guid uuid, CancellationToken ct)
    {
        if (Actor is not { } actor) return Forbid();
        var (informe, _) = await Documento(uuid, actor, ct);
        if (informe is null) return NotFound();
        var encabezado = $"Informe social {uuid}\nPaciente {informe.Paciente}\n" +
            $"Generado {informe.Fecha:yyyy-MM-dd HH:mm} UTC\nFirmado: {(informe.Firmado ? "Sí" : "No")}\n\n";
        return File(DocumentoPdf.Crear(encabezado + DocumentoPdf.TextoInforme(informe.Contenido)),
            "application/pdf", $"informe-{uuid}.pdf");
    }

    [HttpGet("estudios/{uuid:guid}/pdf")]
    public async Task<IActionResult> EstudioPdf(Guid uuid, CancellationToken ct)
    {
        if (Actor is not { } actor) return Forbid();
        var (_, estudio) = await Documento(uuid, actor, ct, estudio: true);
        if (estudio is null) return NotFound();
        var texto = FormattableString.Invariant(
            $"Estudio socioeconómico {uuid}\nPaciente {estudio.Paciente}\nFecha {estudio.Fecha:yyyy-MM-dd}\nNivel: {estudio.Nivel}\nEstado: {estudio.Estado}\nIngreso familiar: {estudio.IngresoFamiliar}\nDependientes: {estudio.Dependientes}\nVivienda: {estudio.Vivienda}\nOcupación: {estudio.Ocupacion}\nPuntaje: {estudio.Puntaje}\nProvisional: {(estudio.EsProvisional ? "Sí" : "No")}\nVencimiento: {estudio.FechaVencimiento:yyyy-MM-dd}");
        return File(DocumentoPdf.Crear(texto), "application/pdf", $"estudio-{uuid}.pdf");
    }

    private async Task<(InformeSocialDto?, EstudioConsulta?)> Documento(Guid uuid, ActorTrabajoSocial actor,
        CancellationToken ct, bool estudio = false)
    {
        var filtro = new FiltroConsulta { Uuid = uuid, Limite = 1 };
        if (estudio)
            return (null, (await mediator.Send(new EstudiosQuery(actor, filtro), ct)).SingleOrDefault());
        return ((await mediator.Send(new InformeSocialQuery(actor, filtro), ct)).SingleOrDefault(), null);
    }

    [HttpGet("formatos-egreso-rn/{uuid:guid}/pdf")]
    public async Task<IActionResult> FormatoPdf(Guid uuid, CancellationToken ct)
    {
        if (Actor is not { } actor) return Forbid();
        var formato = (await mediator.Send(new FormatoEgresoRnQuery(actor,
            new FiltroConsulta { Uuid = uuid, Limite = 1 }), ct)).SingleOrDefault();
        if (formato is null) return NotFound();
        if (!formato.Autorizado) return Conflict(new { mensaje = "El formato está pendiente de autorización" });
        return ArchivoFormato(formato);
    }

    internal static FileContentResult ArchivoFormato(FormatoEgresoRnDto formato)
    {
        var texto = $"Formato de egreso del recién nacido\nFolio: {formato.Uuid}\n" +
            $"Madre: {formato.PacienteMadre}\nRecién nacido: {formato.PacienteBebe}\n" +
            $"Solicitado por: {formato.SolicitadoPor}\nRecibe: {formato.QuienRecibe}\n" +
            $"Fecha de generación: {formato.Fecha:yyyy-MM-dd HH:mm} UTC\nFirmado y autorizado";
        return new FileContentResult(DocumentoPdf.Crear(texto), "application/pdf")
        {
            FileDownloadName = $"egreso-rn-{formato.Uuid}.pdf"
        };
    }

    [HttpGet("derivaciones/{uuid:guid}/pdf")]
    public async Task<IActionResult> DerivacionPdf(Guid uuid, CancellationToken ct)
    {
        if (Actor is not { } actor) return Forbid();
        var derivacion = (await mediator.Send(new DerivacionQuery(actor,
            new FiltroConsulta { Uuid = uuid, Limite = 1 }), ct)).SingleOrDefault();
        if (derivacion is null) return NotFound();
        var texto = $"Derivación interna {uuid}\nPaciente: {derivacion.Paciente}\n" +
            $"Destino: {derivacion.ModuloDestino}\nMotivo: {derivacion.Motivo}\nPrioridad: {derivacion.Prioridad}\n" +
            $"Estado: {derivacion.Estado}\nFecha: {derivacion.Fecha:yyyy-MM-dd HH:mm} UTC";
        return File(DocumentoPdf.Crear(texto), "application/pdf", $"derivacion-{uuid}.pdf");
    }
}
