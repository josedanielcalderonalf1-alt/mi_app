import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/onboarding_provider.dart';
import '../../../../core/providers/projects_provider.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../theme/app_colors.dart';
import '../templates/payment_receipt_template.dart';
import 'pdf_preview_screen.dart';

class ReceiptFormScreen extends ConsumerStatefulWidget {
  final String projectId;

  const ReceiptFormScreen({super.key, required this.projectId});

  @override
  ConsumerState<ReceiptFormScreen> createState() => _ReceiptFormScreenState();
}

class _ReceiptFormScreenState extends ConsumerState<ReceiptFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _conceptController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _amountController.dispose();
    _conceptController.dispose();
    super.dispose();
  }

  void _generateReceipt() {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text) ?? 0.0;
    if (amount <= 0) return;

    final project = ref.read(projectsProvider.notifier).getProjectById(widget.projectId);
    final profile = ref.read(onboardingProvider);
    
    if (project == null) return;

    setState(() => _isLoading = true);

    // Navegar directamente a la vista previa pasando el builder del PDF
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PdfPreviewScreen(
          title: 'Recibo de Pago',
          subtitle: 'Obra: ${project.name}',
          pdfFileName: 'Recibo_${project.name.replaceAll(' ', '_')}.pdf',
          buildPdf: (format) => PaymentReceiptTemplate.generate(
            businessProfile: profile,
            project: project,
            amount: amount,
            concept: _conceptController.text.trim(),
            date: DateTime.now(),
          ).then((doc) => doc.save()),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onboarding = ref.watch(onboardingProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Emitir Recibo', style: TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryContainer))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppColors.paddingPage),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Monto y Concepto', style: theme.textTheme.titleMedium?.copyWith(color: AppColors.primaryContainer, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Genera un recibo rápido para entregarle a tu cliente.', style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant)),
                    const SizedBox(height: 24),
                    
                    AppTextField(
                      controller: _amountController,
                      label: 'Monto Recibido (${onboarding.currencySymbol}) *',
                      prefixIcon: Icons.attach_money,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Requerido';
                        if (double.tryParse(value) == null) return 'Monto inválido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _conceptController,
                      label: 'Concepto *',
                      hint: 'Ej. Adelanto para compra de cerámicos',
                      prefixIcon: Icons.description_outlined,
                      maxLines: 2,
                      validator: (value) => value!.isEmpty ? 'Requerido' : null,
                    ),
                    
                    const SizedBox(height: 48),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _generateReceipt,
                        icon: const Icon(Icons.picture_as_pdf_outlined),
                        label: const Text('Generar Recibo PDF', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryContainer,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
