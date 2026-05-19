import 'dart:typed_data';
import 'package:printing/printing.dart';
import '../models/quote_data.dart';
import '../templates/quote_template.dart';

class PdfGeneratorService {
  // Genera los bytes del PDF de la cotización
  static Future<Uint8List> generateQuotePdf(QuoteData data) async {
    final document = QuoteTemplate.buildDocument(data);
    return await document.save();
  }

  // Comparte directamente el PDF (ej. WhatsApp, Correo, etc.)
  static Future<void> shareQuotePdf(QuoteData data) async {
    final bytes = await generateQuotePdf(data);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'Cotizacion_${data.quoteNumber}_${data.projectName.replaceAll(" ", "_")}.pdf',
    );
  }

  // Envía a imprimir directamente o abre el diálogo de sistema
  static Future<void> printQuotePdf(QuoteData data) async {
    final bytes = await generateQuotePdf(data);
    await Printing.layoutPdf(
      onLayout: (format) async => bytes,
      name: 'Cotizacion_${data.quoteNumber}',
    );
  }
}
