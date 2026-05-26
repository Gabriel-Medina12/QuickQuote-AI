import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfService {
  static Future<void> generateAndSharePdf(Map<String, dynamic> quoteData, {String? businessName, String? logoBase64}) async {
    final pdf = pw.Document();
    
    final materials = quoteData['materials'] as List<dynamic>? ?? [];
    final labor = quoteData['labor'] as List<dynamic>? ?? [];
    final clientName = quoteData['clientName'] ?? 'Cliente';

    // Cargar imagen del logo desde Base64 si existe
    pw.ImageProvider? logoImage;
    if (logoBase64 != null) {
      try {
        logoImage = pw.MemoryImage(base64Decode(logoBase64));
      } catch (e) {
        print('Error cargando logo para PDF: $e');
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return [
            // Header con Identidad de Marca
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    if (logoImage != null)
                      pw.Container(
                        width: 60,
                        height: 60,
                        margin: const pw.EdgeInsets.only(right: 15),
                        child: pw.Image(logoImage),
                      ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          businessName?.toUpperCase() ?? 'QUICKQUOTE',
                          style: pw.TextStyle(
                            fontSize: 22,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blueGrey900,
                          ),
                        ),
                        pw.Text(
                          'Soluciones Profesionales',
                          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('PRESUPUESTO', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                    pw.Text('FECHA: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}'),
                  ],
                ),
              ],
            ),
            
            pw.SizedBox(height: 10),
            pw.Divider(thickness: 2, color: PdfColors.blueGrey900),
            pw.SizedBox(height: 30),

            // Bloque de Cliente
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
              ),
              child: pw.Row(
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('PRESUPUESTO PARA:', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
                      pw.Text(clientName, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),

            pw.SizedBox(height: 30),

            // Título del Proyecto
            pw.Text(
              quoteData['title'] ?? 'Descripción del Trabajo',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey800),
            ),
            pw.SizedBox(height: 5),
            pw.Text(
              'Tiempo estimado de ejecución: ${quoteData['estimatedTime'] ?? 'No especificado'}',
              style: pw.TextStyle(fontSize: 11, color: PdfColors.grey700, fontStyle: pw.FontStyle.italic),
            ),
            
            pw.SizedBox(height: 30),

            // Tablas de Costos
            if (materials.isNotEmpty) ...[
              _buildSectionHeader('DESGLOSE DE MATERIALES'),
              _buildTable(context, ['Descripción', 'Cantidad', 'Precio Est.'], materials.map((m) => [
                m['name'] ?? '',
                m['quantity'] ?? '',
                m['estimatedPrice'] ?? '',
              ]).toList()),
              pw.SizedBox(height: 25),
            ],

            if (labor.isNotEmpty) ...[
              _buildSectionHeader('MANO DE OBRA Y SERVICIOS'),
              _buildTable(context, ['Concepto', 'Detalle', 'Precio Est.'], labor.map((l) => [
                l['name'] ?? '',
                l['description'] ?? '',
                l['estimatedPrice'] ?? '',
              ]).toList()),
              pw.SizedBox(height: 25),
            ],

            pw.Spacer(),

            // Footer con Total y Notas
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('NOTAS:', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)),
                    pw.Text('• Este presupuesto es una estimación basada en la descripción inicial.', style: const pw.TextStyle(fontSize: 8)),
                    pw.Text('• Válido por 15 días calendario.', style: const pw.TextStyle(fontSize: 8)),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('TOTAL ESTIMADO', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
                    pw.Text(
                      quoteData['totalCost'] ?? '\$0.00',
                      style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900),
                    ),
                  ],
                ),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'Cotizacion_${clientName.replaceAll(' ', '_')}.pdf',
    );
  }

  static pw.Widget _buildSectionHeader(String title) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 5),
      decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
      margin: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Text(title, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey700)),
    );
  }

  static pw.Widget _buildTable(pw.Context context, List<String> headers, List<List<dynamic>> data) {
    return pw.TableHelper.fromTextArray(
      context: context,
      border: null,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 10),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey800),
      cellHeight: 25,
      cellStyle: const pw.TextStyle(fontSize: 10),
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.center,
        2: pw.Alignment.centerRight,
      },
      headers: headers,
      data: data,
    );
  }
}
