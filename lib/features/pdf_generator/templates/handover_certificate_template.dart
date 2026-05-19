import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../../../../core/providers/onboarding_provider.dart';
import '../../../../core/providers/projects_provider.dart';
import '../components/pdf_components.dart';

class HandoverCertificateTemplate {
  static Future<pw.Document> generate({
    required OnboardingState businessProfile,
    required Project project,
    required int warrantyMonths,
    required String observations,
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

    await initializeDateFormatting('es', null);
    final dateFormat = DateFormat('dd \'de\' MMMM \'de\' yyyy', 'es');
    final docNumber = 'ACT-${project.id.substring(0, 8).toUpperCase()}';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => PdfComponents.buildHeader(
          documentTitle: 'ACTA DE CONFORMIDAD',
          documentNumber: docNumber,
          contractorName: businessProfile.companyName,
          contractorPhone: 'No registrado',
          contractorEmail: 'No registrado',
          slogan: businessProfile.companySlogan,
          ruc: businessProfile.companyRuc,
          address: businessProfile.companyAddress,
          corporateColor: corpColor,
          logoImage: logoImage,
        ),
        footer: PdfComponents.buildFooter,
        build: (context) => [
          pw.SizedBox(height: 20),
          
          pw.Text('ACTA DE ENTREGA Y RECEPCIÓN DE OBRA', 
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: corpColor),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 24),
          
          pw.RichText(
            text: pw.TextSpan(
              style: const pw.TextStyle(fontSize: 11, color: PdfComponents.primaryColor, lineSpacing: 5),
              children: [
                const pw.TextSpan(text: 'Conste por el presente documento, el acta de entrega y recepción de la obra denominada: '),
                pw.TextSpan(text: '"${project.name}"', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                const pw.TextSpan(text: ', ubicada en '),
                pw.TextSpan(text: project.address ?? 'No especificada', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                const pw.TextSpan(text: '.'),
              ],
            ),
          ),
          
          pw.SizedBox(height: 16),
          
          pw.Text(
            'Reunidos el día ${dateFormat.format(DateTime.now())}, por una parte el CONTRATISTA: ${businessProfile.companyName} ${businessProfile.companyRuc.isNotEmpty ? "(RUC: ${businessProfile.companyRuc})" : ""} y por otra parte el CLIENTE: ${project.clientName ?? 'No especificado'}.',
            style: const pw.TextStyle(fontSize: 11, lineSpacing: 5),
          ),
          
          pw.SizedBox(height: 16),
          
          pw.Text('AMBAS PARTES DECLARAN:', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          
          pw.Bullet(text: 'Que los trabajos se han ejecutado de acuerdo a los términos y condiciones pactados en el presupuesto/contrato original.'),
          pw.Bullet(text: 'Que el CLIENTE recibe a su entera satisfacción la obra terminada, declarando que no existen defectos visibles.'),
          
          pw.SizedBox(height: 16),
          PdfComponents.buildSectionTitle('Garantía', corporateColor: corpColor),
          pw.Text(
            'El contratista otorga una garantía por posibles vicios ocultos o defectos de ejecución por un periodo de $warrantyMonths meses a partir de la firma de este documento. Esta garantía no cubre daños por mal uso, desgaste natural o terceros.',
            style: const pw.TextStyle(fontSize: 11, lineSpacing: 5),
          ),

          if (observations.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            PdfComponents.buildSectionTitle('Observaciones Finales', corporateColor: corpColor),
            pw.Text(observations, style: const pw.TextStyle(fontSize: 11, lineSpacing: 5)),
          ],

          pw.SizedBox(height: 24),
          pw.Text(
            'En señal de conformidad y aprobación, se firma la presente acta en dos ejemplares de igual valor.',
            style: const pw.TextStyle(fontSize: 11, lineSpacing: 5),
            textAlign: pw.TextAlign.center,
          ),
          
          pw.SizedBox(height: 80),
          
          // Firmas
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
            children: [
              pw.Column(
                children: [
                  pw.Container(width: 200, height: 1, color: PdfComponents.primaryColor),
                  pw.SizedBox(height: 8),
                  pw.Text(project.clientName ?? 'No especificado', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                  pw.Text('Firma del Cliente', style: const pw.TextStyle(fontSize: 10, color: PdfComponents.neutralDark)),
                ],
              ),
              pw.Column(
                children: [
                  pw.Container(width: 200, height: 1, color: PdfComponents.primaryColor),
                  pw.SizedBox(height: 8),
                  pw.Text(businessProfile.companyName, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                  pw.Text('Firma del Contratista', style: const pw.TextStyle(fontSize: 10, color: PdfComponents.neutralDark)),
                  if (businessProfile.companyRuc.isNotEmpty)
                    pw.Text('RUC: ${businessProfile.companyRuc}', style: const pw.TextStyle(fontSize: 9, color: PdfComponents.neutralDark)),
                ],
              ),
            ],
          ),
        ],
      ),
    );

    return pdf;
  }
}
