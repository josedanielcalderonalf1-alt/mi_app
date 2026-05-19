import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../../../../core/providers/onboarding_provider.dart';
import '../../../../core/providers/projects_provider.dart';
import '../../../../core/models/expense.dart';
import '../components/pdf_components.dart';

class ExpenseReportTemplate {
  static Future<pw.Document> generate({
    required OnboardingState businessProfile,
    required Project project,
    required List<Expense> expenses,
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
    final totalMaterial = expenses.where((e) => e.type == ExpenseType.material).fold(0.0, (sum, e) => sum + e.total);
    final totalLabor = expenses.where((e) => e.type == ExpenseType.labor).fold(0.0, (sum, e) => sum + e.total);
    final totalExpenses = totalMaterial + totalLabor;
    final profitMargin = project.budget - totalExpenses;
    
    final dateFormat = DateFormat('dd/MM/yyyy');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => PdfComponents.buildHeader(
          documentTitle: 'LIQUIDACIÓN DE GASTOS',
          documentNumber: 'RPT-${project.id.substring(0, 8).toUpperCase()}',
          contractorName: businessProfile.companyName,
          contractorPhone: 'No registrado', // Could be added to profile later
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
          
          // Información de la Obra
          PdfComponents.buildSectionTitle('Información del Proyecto', corporateColor: corpColor),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow('Obra:', project.name),
                    _buildInfoRow('Cliente:', project.clientName ?? 'No especificado'),
                    _buildInfoRow('Dirección:', project.address ?? 'No especificada'),
                  ],
                ),
              ),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow('Fecha de Inicio:', dateFormat.format(project.startDate ?? DateTime.now())),
                    _buildInfoRow('Fecha de Reporte:', dateFormat.format(DateTime.now())),
                    _buildInfoRow('Estado:', project.status),
                  ],
                ),
              ),
            ],
          ),
          
          pw.SizedBox(height: 24),
          
          // Resumen Financiero
          PdfComponents.buildSectionTitle('Resumen Financiero', corporateColor: corpColor),
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: PdfComponents.neutralLight,
              border: pw.Border.all(color: PdfComponents.borderColor),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _buildSummaryBox('PRESUPUESTO', '$currency ${project.budget.toStringAsFixed(2)}', PdfColors.blue800),
                _buildSummaryBox('TOTAL GASTADO', '$currency ${totalExpenses.toStringAsFixed(2)}', PdfColors.red800),
                _buildSummaryBox('MARGEN', '$currency ${profitMargin.toStringAsFixed(2)}', profitMargin >= 0 ? PdfColors.green800 : PdfColors.red800),
              ],
            ),
          ),
          
          pw.SizedBox(height: 12),
          
          pw.Row(
            children: [
              pw.Expanded(child: _buildSubSummaryBox('Gastos Materiales', '$currency ${totalMaterial.toStringAsFixed(2)}')),
              pw.SizedBox(width: 12),
              pw.Expanded(child: _buildSubSummaryBox('Gastos Mano de Obra', '$currency ${totalLabor.toStringAsFixed(2)}')),
            ],
          ),

          pw.SizedBox(height: 24),

          // Tabla de Gastos Detallada
          PdfComponents.buildSectionTitle('Desglose de Gastos', corporateColor: corpColor),
          if (expenses.isEmpty)
            pw.Text('No hay gastos registrados en esta obra.', style: const pw.TextStyle(color: PdfColors.grey600))
          else
            pw.TableHelper.fromTextArray(
              context: context,
              headerDecoration: pw.BoxDecoration(color: corpColor),
              headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 10),
              rowDecoration: const pw.BoxDecoration(
                border: pw.Border(bottom: pw.BorderSide(color: PdfComponents.borderColor, width: 0.5)),
              ),
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellPadding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              headers: ['Fecha', 'Tipo', 'Descripción', 'Monto'],
              data: expenses.map((e) => [
                dateFormat.format(e.createdAt),
                e.type == ExpenseType.material ? 'Material' : 'Mano de Obra',
                e.description,
                '$currency ${e.total.toStringAsFixed(2)}',
              ]).toList(),
              columnWidths: {
                0: const pw.FlexColumnWidth(2),
                1: const pw.FlexColumnWidth(2),
                2: const pw.FlexColumnWidth(4),
                3: const pw.FlexColumnWidth(2),
              },
            ),
        ],
      ),
    );

    return pdf;
  }

  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        children: [
          pw.SizedBox(width: 80, child: pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10, color: PdfComponents.neutralDark))),
          pw.Expanded(child: pw.Text(value, style: const pw.TextStyle(fontSize: 10))),
        ],
      ),
    );
  }

  static pw.Widget _buildSummaryBox(String title, String value, PdfColor valueColor) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title, style: const pw.TextStyle(fontSize: 9, color: PdfComponents.neutralDark)),
        pw.SizedBox(height: 4),
        pw.Text(value, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: valueColor)),
      ],
    );
  }

  static pw.Widget _buildSubSummaryBox(String title, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfComponents.borderColor),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(title, style: const pw.TextStyle(fontSize: 9, color: PdfComponents.neutralDark)),
          pw.Text(value, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }
}
