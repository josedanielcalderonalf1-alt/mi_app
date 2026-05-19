import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfComponents {
  static const PdfColor primaryColor = PdfColor.fromInt(0xFF0F172A); // Slate 900
  static const PdfColor secondaryColor = PdfColor.fromInt(0xFF0284C7); // Sky 600
  static const PdfColor neutralDark = PdfColor.fromInt(0xFF334155); // Slate 700
  static const PdfColor neutralLight = PdfColor.fromInt(0xFFF8FAFC); // Slate 50
  static const PdfColor borderColor = PdfColor.fromInt(0xFFE2E8F0); // Slate 200

  // Encabezado profesional para documentos
  static pw.Widget buildHeader({
    required String documentTitle,
    required String documentNumber,
    required String contractorName,
    required String contractorPhone,
    required String contractorEmail,
    String? slogan,
    String? address,
    String? ruc,
    pw.ImageProvider? logoImage,
    PdfColor? corporateColor,
  }) {
    final themeColor = corporateColor ?? secondaryColor;
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 24),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: borderColor, width: 2)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Logo o Nombre del Contratista
          pw.Expanded(
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (logoImage != null) ...[
                  pw.Container(
                    width: 60,
                    height: 60,
                    child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                  ),
                  pw.SizedBox(width: 16),
                ],
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        contractorName,
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        slogan?.isNotEmpty == true ? slogan! : 'Servicios de Construcción y Remodelación',
                        style: const pw.TextStyle(fontSize: 10, color: neutralDark),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text('Tel: $contractorPhone  •  Email: $contractorEmail', style: const pw.TextStyle(fontSize: 10, color: neutralDark)),
                      if (ruc?.isNotEmpty == true) ...[
                        pw.SizedBox(height: 2),
                        pw.Text('RUC/ID: $ruc', style: const pw.TextStyle(fontSize: 10, color: neutralDark)),
                      ],
                      if (address?.isNotEmpty == true) ...[
                        pw.SizedBox(height: 2),
                        pw.Text('Dir: $address', style: const pw.TextStyle(fontSize: 10, color: neutralDark)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Tipo de Documento y Número
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                documentTitle.toUpperCase(),
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                  color: themeColor,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                documentNumber,
                style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: primaryColor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Título de sección elegante
  static pw.Widget buildSectionTitle(String title, {PdfColor? corporateColor}) {
    final themeColor = corporateColor ?? secondaryColor;
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 16, bottom: 12),
      padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: pw.BoxDecoration(
        color: neutralLight,
        border: pw.Border(left: pw.BorderSide(color: themeColor, width: 4)),
      ),
      child: pw.Text(
        title.toUpperCase(),
        style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: primaryColor),
      ),
    );
  }

  // Pie de página con número de página
  static pw.Widget buildFooter(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 24),
      padding: const pw.EdgeInsets.only(top: 12),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: borderColor, width: 1)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Documento generado por ObrasCheck 2.0',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
          pw.Text(
            'Página ${context.pageNumber} de ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ],
      ),
    );
  }
}
