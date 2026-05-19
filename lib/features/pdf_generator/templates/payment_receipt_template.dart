import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../../../../core/providers/onboarding_provider.dart';
import '../../../../core/providers/projects_provider.dart';
import '../components/pdf_components.dart';

class PaymentReceiptTemplate {
  static Future<pw.Document> generate({
    required OnboardingState businessProfile,
    required Project project,
    required double amount,
    required String concept,
    required DateTime date,
  }) async {
    final pdf = pw.Document();
    
    // Configurar color corporativo y logo
    final PdfColor corpColor = PdfColor.fromInt(businessProfile.corporateColor.toARGB32());
    pw.ImageProvider? logoImage;
    if (businessProfile.companyLogoPath.isNotEmpty) {
      try {
        final file = File(businessProfile.companyLogoPath);
        if (file.existsSync()) {
          logoImage = pw.MemoryImage(file.readAsBytesSync());
        }
      } catch (_) {}
    }

    final currency = businessProfile.currencySymbol;
    final dateFormat = DateFormat('dd/MM/yyyy');
    final receiptNumber = 'REC-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            PdfComponents.buildHeader(
              documentTitle: 'RECIBO DE PAGO',
              documentNumber: receiptNumber,
              contractorName: businessProfile.companyName,
              contractorPhone: 'No registrado',
              contractorEmail: 'No registrado',
              slogan: businessProfile.companySlogan,
              ruc: businessProfile.companyRuc,
              address: businessProfile.companyAddress,
              corporateColor: corpColor,
              logoImage: logoImage,
            ),
            
            pw.SizedBox(height: 40),
            
            // Cuerpo del recibo
            pw.Container(
              padding: const pw.EdgeInsets.all(24),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: corpColor, width: 2),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                color: PdfComponents.neutralLight,
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Fecha: ${dateFormat.format(date)}', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: pw.BoxDecoration(
                          color: corpColor.withAlpha(0.15), // 15% opacity
                          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                        ),
                        child: pw.Text('POR: $currency ${amount.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: corpColor)),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 24),
                  
                  pw.RichText(
                    text: pw.TextSpan(
                      style: const pw.TextStyle(fontSize: 12, color: PdfComponents.primaryColor, lineSpacing: 4),
                      children: [
                        const pw.TextSpan(text: 'He recibido de: '),
                        pw.TextSpan(text: project.clientName ?? 'No especificado', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        const pw.TextSpan(text: '\nLa cantidad de: '),
                        pw.TextSpan(text: '$currency ${amount.toStringAsFixed(2)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        const pw.TextSpan(text: '\n\nPor concepto de:\n'),
                        pw.TextSpan(text: concept, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                        const pw.TextSpan(text: '\n\nCorrespondiente a la obra: '),
                        pw.TextSpan(text: project.name, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        const pw.TextSpan(text: '\nUbicada en: '),
                        pw.TextSpan(text: project.address ?? 'No especificada'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            pw.Spacer(),
            
            // Firmas
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
              children: [
                pw.Column(
                  children: [
                    pw.Container(width: 150, height: 1, color: PdfComponents.primaryColor),
                    pw.SizedBox(height: 8),
                    pw.Text('Firma del Cliente', style: const pw.TextStyle(fontSize: 10)),
                    pw.Text(project.clientName ?? 'No especificado', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.Container(width: 150, height: 1, color: PdfComponents.primaryColor),
                    pw.SizedBox(height: 8),
                    pw.Text('Firma del Contratista', style: const pw.TextStyle(fontSize: 10)),
                    pw.Text(businessProfile.companyName, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
              ],
            ),
            
            pw.SizedBox(height: 40),
            PdfComponents.buildFooter(context),
          ],
        ),
      ),
    );

    return pdf;
  }
}
