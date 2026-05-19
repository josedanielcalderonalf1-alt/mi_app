import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/onboarding_provider.dart';
import '../../../../core/providers/projects_provider.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../theme/app_colors.dart';
import '../templates/handover_certificate_template.dart';
import 'pdf_preview_screen.dart';

class HandoverFormScreen extends ConsumerStatefulWidget {
  final String projectId;

  const HandoverFormScreen({super.key, required this.projectId});

  @override
  ConsumerState<HandoverFormScreen> createState() => _HandoverFormScreenState();
}

class _HandoverFormScreenState extends ConsumerState<HandoverFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _warrantyController = TextEditingController(text: '6');
  final _observationsController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _warrantyController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  void _generateCertificate() {
    if (!_formKey.currentState!.validate()) return;

    final warrantyMonths = int.tryParse(_warrantyController.text) ?? 0;
    
    final project = ref.read(projectsProvider.notifier).getProjectById(widget.projectId);
    final profile = ref.read(onboardingProvider);
    
    if (project == null) return;

    setState(() => _isLoading = true);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PdfPreviewScreen(
          title: 'Acta de Conformidad',
          subtitle: 'Obra: ${project.name}',
          pdfFileName: 'Acta_${project.name.replaceAll(' ', '_')}.pdf',
          buildPdf: (format) => HandoverCertificateTemplate.generate(
            businessProfile: profile,
            project: project,
            warrantyMonths: warrantyMonths,
            observations: _observationsController.text.trim(),
          ).then((doc) => doc.save()),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Acta de Entrega', style: TextStyle(fontWeight: FontWeight.w600)),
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
                    Text('Datos Finales', style: theme.textTheme.titleMedium?.copyWith(color: AppColors.primaryContainer, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Con este documento tu cliente da por aceptada la obra y corre tu garantía.', style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant)),
                    const SizedBox(height: 24),
                    
                    AppTextField(
                      controller: _warrantyController,
                      label: 'Tiempo de Garantía (Meses) *',
                      prefixIcon: Icons.shield_outlined,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Requerido';
                        if (int.tryParse(value) == null) return 'Número inválido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _observationsController,
                      label: 'Observaciones Adicionales (Opcional)',
                      hint: 'Ej. Se dejan recomendaciones de pintura',
                      prefixIcon: Icons.notes_outlined,
                      maxLines: 3,
                    ),
                    
                    const SizedBox(height: 48),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _generateCertificate,
                        icon: const Icon(Icons.picture_as_pdf_outlined),
                        label: const Text('Generar Acta PDF', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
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
