import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/quote_data.dart';
import '../components/pdf_components.dart';

class QuoteTemplate {
  static pw.Document buildDocument(QuoteData data) {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        header: (context) => PdfComponents.buildHeader(
          documentTitle: 'Cotización / Presupuesto',
          documentNumber: 'N° ${data.quoteNumber}',
          contractorName: data.contractorName,
          contractorPhone: data.contractorPhone,
          contractorEmail: data.contractorEmail,
        ),
        footer: (context) => PdfComponents.buildFooter(context),
        build: (context) => [
          pw.SizedBox(height: 20),

          // Datos del Cliente y Proyecto
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('PREPARADO PARA:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfComponents.neutralDark)),
                    pw.SizedBox(height: 4),
                    pw.Text(data.clientName, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfComponents.primaryColor)),
                    pw.SizedBox(height: 8),
                    pw.Text('PROYECTO:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfComponents.neutralDark)),
                    pw.SizedBox(height: 4),
                    pw.Text(data.projectName, style: pw.TextStyle(fontSize: 12, color: PdfComponents.primaryColor)),
                    pw.Text(data.projectAddress, style: const pw.TextStyle(fontSize: 10, color: PdfComponents.neutralDark)),
                  ],
                ),
              ),
              pw.SizedBox(width: 20),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('FECHA: ${_formatDate(data.date)}', style: const pw.TextStyle(fontSize: 10, color: PdfComponents.primaryColor)),
                    pw.SizedBox(height: 4),
                    pw.Text('VÁLIDO HASTA: ${_formatDate(data.validUntil)}', style: const pw.TextStyle(fontSize: 10, color: PdfComponents.primaryColor)),
                  ],
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 24),
          PdfComponents.buildSectionTitle('Desglose de Partidas / Servicios'),

          // Tabla de partidas
          pw.TableHelper.fromTextArray(
            border: pw.TableBorder.all(color: PdfComponents.borderColor, width: 0.5),
            headerDecoration: const pw.BoxDecoration(color: PdfComponents.primaryColor),
            headerStyle: pw.TextStyle(color: PdfColors.white, fontSize: 10, fontWeight: pw.FontWeight.bold),
            cellStyle: const pw.TextStyle(fontSize: 10, color: PdfComponents.primaryColor),
            cellPadding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            columnWidths: {
              0: const pw.FlexColumnWidth(4),
              1: const pw.FlexColumnWidth(1),
              2: const pw.FlexColumnWidth(1.2),
              3: const pw.FlexColumnWidth(1.5),
            },
            headers: ['Descripción de la Partida', 'Cant.', 'Precio Unit.', 'Total'],
            data: data.items.map((item) {
              return [
                item.description,
                '${item.quantity.toStringAsFixed(1)} ${item.unit}',
                '${data.currencySymbol} ${item.unitPrice.toStringAsFixed(2)}',
                '${data.currencySymbol} ${item.total.toStringAsFixed(2)}',
              ];
            }).toList(),
          ),

          pw.SizedBox(height: 16),

          // Totales
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Container(
                width: 220,
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfComponents.neutralLight,
                  border: pw.Border.all(color: PdfComponents.borderColor),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                ),
                child: pw.Column(
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Subtotal:', style: const pw.TextStyle(fontSize: 10, color: PdfComponents.neutralDark)),
                        pw.Text('${data.currencySymbol} ${data.subtotal.toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 10, color: PdfComponents.primaryColor)),
                      ],
                    ),
                    pw.SizedBox(height: 8),
                    pw.Divider(color: PdfComponents.borderColor),
                    pw.SizedBox(height: 8),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('TOTAL ESTIMADO:', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfComponents.primaryColor)),
                        pw.Text('${data.currencySymbol} ${data.total.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfComponents.secondaryColor)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 24),

          // Condiciones de Pago y Notas
          if (data.paymentTerms.isNotEmpty) ...[
            PdfComponents.buildSectionTitle('Condiciones de Pago'),
            pw.Text(data.paymentTerms, style: const pw.TextStyle(fontSize: 10, color: PdfComponents.neutralDark)),
            pw.SizedBox(height: 16),
          ],

          if (data.notes.isNotEmpty) ...[
            PdfComponents.buildSectionTitle('Notas y Consideraciones'),
            pw.Text(data.notes, style: const pw.TextStyle(fontSize: 10, color: PdfComponents.neutralDark)),
          ],

          pw.SizedBox(height: 36),

          // Espacio para firmas
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
            children: [
              pw.Column(
                children: [
                  pw.Container(
                    width: 150,
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(bottom: pw.BorderSide(color: PdfComponents.primaryColor, width: 1)),
                    ),
                    child: pw.SizedBox(height: 40),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text('Firma del Contratista', style: const pw.TextStyle(fontSize: 10, color: PdfComponents.neutralDark)),
                ],
              ),
              pw.Column(
                children: [
                  pw.Container(
                    width: 150,
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(bottom: pw.BorderSide(color: PdfComponents.primaryColor, width: 1)),
                    ),
                    child: pw.SizedBox(height: 40),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text('Aceptación del Cliente', style: const pw.TextStyle(fontSize: 10, color: PdfComponents.neutralDark)),
                ],
              ),
            ],
          ),
        ],
      ),
    );

    return pdf;
  }

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
