import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../core/models/expense.dart';
import '../../../core/providers/expenses_provider.dart';
import '../../../core/providers/onboarding_provider.dart';
import '../../../theme/app_colors.dart';

class AddMaterialScreen extends ConsumerStatefulWidget {
  final String projectId;
  const AddMaterialScreen({super.key, required this.projectId});

  @override
  ConsumerState<AddMaterialScreen> createState() => _AddMaterialScreenState();
}

class _AddMaterialScreenState extends ConsumerState<AddMaterialScreen> {
  final _descController = TextEditingController();
  final _qtyController = TextEditingController();
  final _priceController = TextEditingController();
  final _providerController = TextEditingController();

  String? _receiptPath;
  bool _isUploading = false;

  @override
  void dispose() {
    _descController.dispose();
    _qtyController.dispose();
    _priceController.dispose();
    _providerController.dispose();
    super.dispose();
  }

  double get _total {
    final qty = double.tryParse(_qtyController.text) ?? 0;
    final price = double.tryParse(_priceController.text) ?? 0;
    return qty * price;
  }

  Future<void> _pickAndUploadImage(ImageSource source) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: source, imageQuality: 80, maxWidth: 1200);
    if (image == null) return;

    setState(() => _isUploading = true);

    try {
      final bytes = await image.readAsBytes();
      final ext = image.name.contains('.') ? image.name.split('.').last : 'jpg';
      final storagePath = '${widget.projectId}/${const Uuid().v4()}.$ext';

      await Supabase.instance.client.storage.from('receipts').uploadBinary(storagePath, bytes);

      setState(() {
        _receiptPath = storagePath;
        _isUploading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Comprobante adjuntado correctamente'), backgroundColor: Color(0xFF10B981)),
        );
      }
    } catch (e) {
      setState(() => _isUploading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al subir imagen: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = ref.watch(onboardingProvider).currencySymbol;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: const Text('Registrar Material'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Descripción
            Text('DESCRIPCIÓN',
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.outline, letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(
                hintText: 'Ej. Cemento Portland Tipo I',
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 24),

            // Cantidad + Precio en fila
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CANTIDAD',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.outline, letterSpacing: 2.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _qtyController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(hintText: 'Ej. 50'),
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('PRECIO UNIT. ($currency)',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.outline, letterSpacing: 2.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(hintText: 'Ej. 28.50'),
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Proveedor
            Text('PROVEEDOR (OPCIONAL)',
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.outline, letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _providerController,
              decoration: const InputDecoration(
                hintText: 'Ej. Sodimac',
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 32),

            // Botón de Comprobante / Foto
            Text('COMPROBANTE / FACTURA',
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.outline, letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                border: Border.all(color: AppColors.surfaceContainerHighest),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      color: _receiptPath != null
                          ? const Color(0xFF10B981).withValues(alpha: 0.2)
                          : AppColors.primaryContainer.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: _isUploading
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            _receiptPath != null ? Icons.check_circle_outline : Icons.receipt_long_outlined,
                            color: _receiptPath != null ? const Color(0xFF10B981) : AppColors.primaryContainer,
                          ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_receiptPath != null ? 'Comprobante adjunto' : 'Adjuntar foto o recibo',
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(_receiptPath != null ? 'Listo para guardar' : 'JPG, PNG o PDF',
                          style: theme.textTheme.bodySmall?.copyWith(color: AppColors.outline),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.camera_alt_outlined, color: AppColors.primaryContainer),
                    onPressed: _isUploading ? null : () => _pickAndUploadImage(ImageSource.camera),
                  ),
                  IconButton(
                    icon: const Icon(Icons.photo_library_outlined, color: AppColors.primaryContainer),
                    onPressed: _isUploading ? null : () => _pickAndUploadImage(ImageSource.gallery),
                  ),
                  if (_receiptPath != null)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppColors.error),
                      onPressed: () => setState(() => _receiptPath = null),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Total preview
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.08),
                border: Border.all(
                  color: theme.colorScheme.primaryContainer.withValues(alpha: 0.2),
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text('TOTAL',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.outline, letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$currency ${_total.toStringAsFixed(2)}',
                    style: theme.textTheme.displayLarge?.copyWith(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Submit
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: (_descController.text.trim().isEmpty || _isUploading) ? null : () {
                  final expense = Expense(
                    id: const Uuid().v4(),
                    projectId: widget.projectId,
                    type: ExpenseType.material,
                    description: _descController.text.trim(),
                    quantity: double.tryParse(_qtyController.text) ?? 1,
                    unitPrice: double.tryParse(_priceController.text) ?? 0,
                    createdAt: DateTime.now(),
                    provider: _providerController.text.trim().isEmpty ? null : _providerController.text.trim(),
                    receiptPath: _receiptPath,
                  );
                  ref.read(expensesProvider.notifier).addExpense(expense);
                  context.pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryContainer,
                  foregroundColor: AppColors.onPrimaryContainer,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: const Text('GUARDAR MATERIAL', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
