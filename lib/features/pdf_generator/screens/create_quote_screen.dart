import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../theme/app_colors.dart';
import '../../../core/providers/onboarding_provider.dart';
import '../../../core/providers/projects_provider.dart';
import '../../../core/providers/expenses_provider.dart';
import '../../../core/providers/quotes_provider.dart';
import '../../../core/models/expense.dart';
import '../models/quote_data.dart';
import '../services/pdf_generator_service.dart';
import 'pdf_preview_screen.dart';

class CreateQuoteScreen extends ConsumerStatefulWidget {
  final String? projectId;
  const CreateQuoteScreen({super.key, this.projectId});

  @override
  ConsumerState<CreateQuoteScreen> createState() => _CreateQuoteScreenState();
}

class _CreateQuoteScreenState extends ConsumerState<CreateQuoteScreen> {
  final _projectNameController = TextEditingController();
  final _clientNameController = TextEditingController();
  final _projectAddressController = TextEditingController();
  final _paymentTermsController = TextEditingController(
    text: '50% de anticipo al iniciar la obra.\n50% contra entrega de la obra terminada.',
  );
  final _notesController = TextEditingController(
    text: 'El presupuesto no incluye materiales salvo que se indique.\n'
        'Los precios son válidos por 15 días a partir de la fecha de emisión.\n'
        'Cualquier trabajo adicional será cotizado por separado.',
  );

  // Items manuales que el usuario agrega
  final List<QuoteItem> _manualItems = [];
  bool _includeRegisteredExpenses = true;

  @override
  void dispose() {
    _projectNameController.dispose();
    _clientNameController.dispose();
    _projectAddressController.dispose();
    _paymentTermsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onboarding = ref.watch(onboardingProvider);
    final project = widget.projectId != null ? ref.watch(projectsProvider.notifier).getProjectById(widget.projectId!) : null;
    final projectExpenses = widget.projectId != null
        ? ref.watch(expensesProvider).where((e) => e.projectId == widget.projectId).toList()
        : <Expense>[];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Crear Cotización'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // ─── Sección: Datos del Cliente y Proyecto ───
          _SectionHeader(title: 'Datos del Presupuesto', icon: Icons.request_quote_outlined),
          const SizedBox(height: 12),
          if (project == null) ...[
            _StyledTextField(
              controller: _projectNameController,
              label: 'Nombre del Proyecto / Obra *',
              hint: 'Ej. Remodelación de Oficina',
              icon: Icons.apartment_outlined,
            ),
            const SizedBox(height: 16),
          ],
          _StyledTextField(
            controller: _clientNameController,
            label: 'Nombre del Cliente *',
            hint: 'Ej. Juan Pérez / Empresa XYZ',
            icon: Icons.badge_outlined,
          ),
          const SizedBox(height: 16),
          _StyledTextField(
            controller: _projectAddressController,
            label: 'Dirección de la Obra',
            hint: 'Ej. Av. Principal 123, Lima',
            icon: Icons.location_on_outlined,
          ),

          const SizedBox(height: 32),

          // ─── Sección: Partidas desde gastos registrados ───
          if (projectExpenses.isNotEmpty) ...[
            _SectionHeader(
              title: 'Gastos Registrados (${projectExpenses.length})',
              icon: Icons.receipt_long_outlined,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              value: _includeRegisteredExpenses,
              onChanged: (v) => setState(() => _includeRegisteredExpenses = v),
              title: Text(
                'Incluir gastos registrados como partidas',
                style: theme.textTheme.bodyMedium,
              ),
              subtitle: Text(
                'Se agregarán automáticamente al presupuesto',
                style: theme.textTheme.bodySmall?.copyWith(color: AppColors.outline),
              ),
              activeTrackColor: AppColors.primaryContainer,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 16),
          ],

          // ─── Sección: Partidas Manuales ───
          _SectionHeader(title: 'Partidas del Presupuesto', icon: Icons.add_circle_outline),
          const SizedBox(height: 12),

          ..._manualItems.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                border: Border.all(color: AppColors.surfaceContainerHighest.withValues(alpha: 0.5)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.description,
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${item.quantity} ${item.unit} × ${onboarding.currencySymbol} ${item.unitPrice.toStringAsFixed(2)} = ${onboarding.currencySymbol} ${item.total.toStringAsFixed(2)}',
                          style: theme.textTheme.bodySmall?.copyWith(color: AppColors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                    onPressed: () => setState(() => _manualItems.removeAt(i)),
                  ),
                ],
              ),
            );
          }),

          // Botón agregar partida
          OutlinedButton.icon(
            onPressed: () => _showAddItemDialog(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Agregar Partida'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryContainer,
              side: BorderSide(color: AppColors.primaryContainer.withValues(alpha: 0.3)),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),

          const SizedBox(height: 32),

          // ─── Sección: Condiciones ───
          _SectionHeader(title: 'Condiciones de Pago', icon: Icons.payments_outlined),
          const SizedBox(height: 12),
          _StyledTextField(
            controller: _paymentTermsController,
            label: 'Términos',
            maxLines: 3,
          ),

          const SizedBox(height: 24),

          _SectionHeader(title: 'Notas', icon: Icons.note_alt_outlined),
          const SizedBox(height: 12),
          _StyledTextField(
            controller: _notesController,
            label: 'Notas adicionales',
            maxLines: 4,
          ),

          const SizedBox(height: 40),

          // ─── Botón Generar PDF y Guardar ───
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: () => _generateQuote(context, project, projectExpenses, onboarding),
              icon: const Icon(Icons.picture_as_pdf_rounded, size: 22),
              label: const Text('Guardar y Generar PDF', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryContainer,
                foregroundColor: AppColors.onPrimaryContainer,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _generateQuote(
    BuildContext context,
    Project? project,
    List<Expense> projectExpenses,
    OnboardingState onboarding,
  ) {
    final projectName = project?.name ?? _projectNameController.text.trim();
    if (projectName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Ingresa el nombre del proyecto'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    if (_clientNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Ingresa el nombre del cliente'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    // Combinar items registrados + manuales
    final List<QuoteItem> allItems = [];

    if (_includeRegisteredExpenses) {
      for (final expense in projectExpenses) {
        allItems.add(QuoteItem(
          description: expense.type == ExpenseType.labor
              ? '${expense.description} (${expense.workerName ?? "M.O."})'
              : expense.description,
          quantity: expense.quantity,
          unitPrice: expense.unitPrice,
          unit: expense.type == ExpenseType.material ? 'und' : 'hrs',
        ));
      }
    }

    allItems.addAll(_manualItems);

    if (allItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Agrega al menos una partida al presupuesto'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final quoteNumber = 'COT-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';

    final quoteData = QuoteData(
      quoteNumber: quoteNumber,
      date: DateTime.now(),
      validUntil: DateTime.now().add(const Duration(days: 15)),
      contractorName: onboarding.companyName.isNotEmpty ? onboarding.companyName : 'Mi Empresa',
      contractorPhone: '',
      contractorEmail: '',
      clientName: _clientNameController.text.trim(),
      projectName: projectName,
      projectAddress: _projectAddressController.text.trim(),
      items: allItems,
      paymentTerms: _paymentTermsController.text.trim(),
      notes: _notesController.text.trim(),
      currencySymbol: onboarding.currencySymbol,
    );

    // Guardar en Supabase a través del provider
    final subtotal = allItems.fold(0.0, (sum, item) => sum + item.total);
    final igv = subtotal * 0.18;
    final total = subtotal + igv;

    final quoteModel = QuoteModel(
      id: const Uuid().v4(),
      projectId: widget.projectId,
      quoteNumber: quoteNumber,
      projectName: projectName,
      clientName: _clientNameController.text.trim(),
      clientAddress: _projectAddressController.text.trim(),
      items: allItems.map((i) => QuoteItemModel(
        description: i.description,
        quantity: i.quantity,
        unitPrice: i.unitPrice,
        unit: i.unit,
      )).toList(),
      subtotal: subtotal,
      igv: igv,
      total: total,
      paymentTerms: _paymentTermsController.text.trim(),
      notes: _notesController.text.trim(),
      status: 'Pendiente',
      createdAt: DateTime.now(),
    );

    ref.read(quotesProvider.notifier).addQuote(quoteModel);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PdfPreviewScreen(
          title: 'Cotización',
          subtitle: 'N° ${quoteData.quoteNumber} — ${quoteData.projectName}',
          pdfFileName: 'Cotizacion_${quoteData.quoteNumber}.pdf',
          buildPdf: (format) => PdfGeneratorService.generateQuotePdf(quoteData),
        ),
      ),
    );
  }

  void _showAddItemDialog(BuildContext context) {
    final descCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final priceCtrl = TextEditingController();
    final unitCtrl = TextEditingController(text: 'und');
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainerHighest,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 48, height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.onSurfaceVariant.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Nueva Partida',
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
                _StyledTextField(controller: descCtrl, label: 'Descripción', hint: 'Ej. Instalación de cerámico'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _StyledTextField(controller: qtyCtrl, label: 'Cantidad', keyboardType: TextInputType.number)),
                    const SizedBox(width: 12),
                    SizedBox(width: 80, child: _StyledTextField(controller: unitCtrl, label: 'Unidad')),
                    const SizedBox(width: 12),
                    Expanded(child: _StyledTextField(controller: priceCtrl, label: 'Precio Unit.', keyboardType: TextInputType.number)),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      final desc = descCtrl.text.trim();
                      final qty = double.tryParse(qtyCtrl.text) ?? 0;
                      final price = double.tryParse(priceCtrl.text) ?? 0;
                      if (desc.isEmpty || qty <= 0 || price <= 0) return;

                      setState(() {
                        _manualItems.add(QuoteItem(
                          description: desc,
                          quantity: qty,
                          unitPrice: price,
                          unit: unitCtrl.text.trim(),
                        ));
                      });
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryContainer,
                      foregroundColor: AppColors.onPrimaryContainer,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text('Agregar', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primaryContainer),
        const SizedBox(width: 10),
        Text(
          title.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.outline,
            letterSpacing: 2.0,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _StyledTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final int maxLines;
  final TextInputType? keyboardType;

  const _StyledTextField({
    required this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.onSurface),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon, size: 20) : null,
        labelStyle: const TextStyle(color: AppColors.outline),
        hintStyle: TextStyle(color: AppColors.outline.withValues(alpha: 0.5)),
        filled: true,
        fillColor: AppColors.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.surfaceContainerHighest.withValues(alpha: 0.5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.surfaceContainerHighest.withValues(alpha: 0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryContainer),
        ),
      ),
    );
  }
}
