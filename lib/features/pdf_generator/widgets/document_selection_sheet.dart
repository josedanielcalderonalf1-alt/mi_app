import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/onboarding_provider.dart';
import '../../../../core/providers/projects_provider.dart';
import '../../../../core/providers/expenses_provider.dart';
import '../../../../theme/app_colors.dart';
import '../screens/create_quote_screen.dart';
import '../screens/receipt_form_screen.dart';
import '../screens/handover_form_screen.dart';
import '../screens/pdf_preview_screen.dart';
import '../templates/expense_report_template.dart';

class DocumentSelectionSheet extends ConsumerWidget {
  final String projectId;

  const DocumentSelectionSheet({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: const Border(top: BorderSide(color: AppColors.border, width: 2)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppColors.radiusXl)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.onSurfaceVariant.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Generar Documento PDF',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: AppColors.primaryContainer),
          ),
          const SizedBox(height: 8),
          Text(
            'Selecciona el tipo de documento que deseas emitir.',
            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          
          _DocumentOption(
            icon: Icons.request_quote_outlined,
            title: 'Cotización / Presupuesto',
            subtitle: 'Enviar una propuesta formal al cliente.',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => CreateQuoteScreen(projectId: projectId)));
            },
          ),
          
          _DocumentOption(
            icon: Icons.receipt_long_outlined,
            title: 'Liquidación de Gastos',
            subtitle: 'Reporte interno con todos los gastos y margen real.',
            onTap: () {
              Navigator.pop(context);
              _generateExpenseReport(context, ref, projectId);
            },
          ),
          
          _DocumentOption(
            icon: Icons.price_check_outlined,
            title: 'Recibo de Pago',
            subtitle: 'Comprobante de adelantos o saldos.',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => ReceiptFormScreen(projectId: projectId)));
            },
          ),
          
          _DocumentOption(
            icon: Icons.verified_outlined,
            title: 'Acta de Conformidad',
            subtitle: 'Firma de finalización de obra y garantías.',
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => HandoverFormScreen(projectId: projectId)));
            },
            isLast: true,
          ),
          
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _generateExpenseReport(BuildContext context, WidgetRef ref, String projectId) {
    final project = ref.read(projectsProvider.notifier).getProjectById(projectId);
    final expenses = ref.read(expensesProvider).where((e) => e.projectId == projectId).toList();
    final profile = ref.read(onboardingProvider);

    if (project == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfPreviewScreen(
          title: 'Liquidación de Gastos',
          subtitle: 'Obra: ${project.name}',
          pdfFileName: 'Liquidacion_${project.name.replaceAll(' ', '_')}.pdf',
          buildPdf: (format) => ExpenseReportTemplate.generate(
            businessProfile: profile,
            project: project,
            expenses: expenses,
          ).then((doc) => doc.save()),
        ),
      ),
    );
  }
}

class _DocumentOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isLast;

  const _DocumentOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.primaryContainer),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.outline)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.outline),
      ),
    );
  }
}
