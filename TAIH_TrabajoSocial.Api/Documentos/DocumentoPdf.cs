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

internal static class DocumentoPdf
{
    internal static string TextoInforme(string? contenido)
    {
        if (string.IsNullOrWhiteSpace(contenido)) return "";
        try
        {
            using var documento = JsonDocument.Parse(contenido);
            var texto = new StringBuilder();
            Agregar(documento.RootElement, texto);
            return texto.ToString();
        }
        catch (JsonException)
        {
            return contenido;
        }
    }

    private static void Agregar(JsonElement valor, StringBuilder texto)
    {
        switch (valor.ValueKind)
        {
            case JsonValueKind.Object:
                foreach (var campo in valor.EnumerateObject())
                {
                    texto.Append(campo.Name.Replace('_', ' ')).AppendLine();
                    Agregar(campo.Value, texto);
                }
                break;
            case JsonValueKind.Array:
                foreach (var elemento in valor.EnumerateArray())
                {
                    Agregar(elemento, texto);
                    texto.AppendLine();
                }
                break;
            default:
                texto.AppendLine(valor.ToString());
                break;
        }
    }

    // PDF de texto con Helvetica WinAnsi, sin instalar un motor de renderizado.
    internal static byte[] Crear(string texto)
    {
        var lineas = new List<string>();
        foreach (var lineaOriginal in texto.Replace("\r", "").Split('\n'))
        {
            var linea = lineaOriginal.Replace('\t', ' ');
            while (linea.Length > 50)
            {
                var corte = linea.LastIndexOf(' ', 49);
                if (corte < 1) corte = 50;
                lineas.Add(linea[..corte]);
                linea = linea[corte..].TrimStart();
            }
            lineas.Add(linea);
        }
        var paginas = lineas.Chunk(50).ToArray();
        using var archivo = new MemoryStream();
        void Escribir(string valor) => archivo.Write(Encoding.ASCII.GetBytes(valor));
        var posiciones = new List<long>();
        void Objeto(int id, string valor)
        {
            posiciones.Add(archivo.Position);
            Escribir($"{id} 0 obj\n{valor}\nendobj\n");
        }

        Escribir("%PDF-1.4\n");
        Objeto(1, "<< /Type /Catalog /Pages 2 0 R >>");
        var hijos = string.Join(" ", Enumerable.Range(0, paginas.Length).Select(i => $"{4 + i * 2} 0 R"));
        Objeto(2, $"<< /Type /Pages /Kids [{hijos}] /Count {paginas.Length} >>");
        Objeto(3, "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>");
        for (var i = 0; i < paginas.Length; i++)
        {
            var numero = 4 + i * 2;
            Objeto(numero, $"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 3 0 R >> >> /Contents {numero + 1} 0 R >>");
            var contenido = new StringBuilder("BT /F1 10 Tf 14 TL 48 744 Td\n");
            foreach (var linea in paginas[i])
            {
                var hexadecimal = Convert.ToHexString(Encoding.Latin1.GetBytes(linea));
                contenido.Append('<').Append(hexadecimal).Append("> Tj T*\n");
            }
            contenido.Append("ET\n");
            Objeto(numero + 1, $"<< /Length {contenido.Length} >>\nstream\n{contenido}endstream");
        }

        var referencia = archivo.Position;
        Escribir($"xref\n0 {posiciones.Count + 1}\n0000000000 65535 f \n");
        foreach (var posicion in posiciones)
            Escribir(posicion.ToString("D10", CultureInfo.InvariantCulture) + " 00000 n \n");
        Escribir($"trailer\n<< /Size {posiciones.Count + 1} /Root 1 0 R >>\nstartxref\n{referencia}\n%%EOF\n");
        return archivo.ToArray();
    }
}
