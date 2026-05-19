import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../core/models/expense.dart';
import '../../../core/providers/expenses_provider.dart';
import '../../../core/providers/onboarding_provider.dart';
import '../../../core/providers/workers_provider.dart';
import '../../../theme/app_colors.dart';

class AddLaborScreen extends ConsumerStatefulWidget {
  final String projectId;
  const AddLaborScreen({super.key, required this.projectId});

  @override
  ConsumerState<AddLaborScreen> createState() => _AddLaborScreenState();
}

class _AddLaborScreenState extends ConsumerState<AddLaborScreen> {
  final _workerController = TextEditingController();
  final _roleController = TextEditingController();
  final _hoursController = TextEditingController();
  final _rateController = TextEditingController();

  String? _receiptPath;
  bool _isUploading = false;

  @override
  void dispose() {
    _workerController.dispose();
    _roleController.dispose();
    _hoursController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  double get _total {
    final hours = double.tryParse(_hoursController.text) ?? 0;
    final rate = double.tryParse(_rateController.text) ?? 0;
    return hours * rate;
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
        title: const Text('Registrar Mano de Obra'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Selector Rápido de Trabajadores Existentes
            Consumer(
              builder: (context, ref, child) {
                final workers = ref.watch(workersProvider);
                if (workers.isEmpty) return const SizedBox.shrink();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SELECCIONAR PERSONAL REGISTRADO',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.primaryContainer, letterSpacing: 2.0, fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: workers.map((w) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ActionChip(
                              avatar: const Icon(Icons.person, size: 16, color: AppColors.primaryContainer),
                              label: Text('${w.name} (${w.role})'),
                              backgroundColor: AppColors.surfaceContainerLowest,
                              side: const BorderSide(color: AppColors.surfaceContainerHighest),
                              onPressed: () {
                                setState(() {
                                  _workerController.text = w.name;
                                  _roleController.text = w.role;
                                  _rateController.text = w.hourlyRate.toStringAsFixed(2);
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                );
              },
            ),

            // Nombre del Trabajador
            Text('NOMBRE DEL TRABAJADOR',
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.outline, letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _workerController,
              decoration: const InputDecoration(
                hintText: 'Ej. Juan Pérez',
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 24),

            // Cargo
            Text('CARGO / ESPECIALIDAD',
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.outline, letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _roleController,
              decoration: const InputDecoration(
                hintText: 'Ej. Albañil, Electricista, Soldador',
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 24),

            // Horas + Tarifa
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('HORAS',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.outline, letterSpacing: 2.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _hoursController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(hintText: 'Ej. 8'),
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
                      Text('TARIFA/HORA ($currency)',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.outline, letterSpacing: 2.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _rateController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(hintText: 'Ej. 15.00'),
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Botón de Comprobante / Foto
            Text('RECIBO / COMPROBANTE DE PAGO',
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
                color: const Color(0xFF1B9E4B).withValues(alpha: 0.08),
                border: Border.all(
                  color: const Color(0xFF1B9E4B).withValues(alpha: 0.2),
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
                onPressed: (_workerController.text.trim().isEmpty || _isUploading) ? null : () {
                  final expense = Expense(
                    id: const Uuid().v4(),
                    projectId: widget.projectId,
                    type: ExpenseType.labor,
                    description: _roleController.text.trim().isEmpty ? 'Mano de Obra' : _roleController.text.trim(),
                    quantity: double.tryParse(_hoursController.text) ?? 1,
                    unitPrice: double.tryParse(_rateController.text) ?? 0,
                    createdAt: DateTime.now(),
                    workerName: _workerController.text.trim(),
                    role: _roleController.text.trim().isEmpty ? null : _roleController.text.trim(),
                    hours: double.tryParse(_hoursController.text),
                    hourlyRate: double.tryParse(_rateController.text),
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
                child: const Text('GUARDAR MANO DE OBRA', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
