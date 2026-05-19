import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/workers_provider.dart';
import '../../../core/providers/onboarding_provider.dart';
import '../../../theme/app_colors.dart';

class WorkersScreen extends ConsumerWidget {
  const WorkersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final workers = ref.watch(workersProvider);
    final currency = ref.watch(onboardingProvider).currencySymbol;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Personal / Cuadrillas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_reaction_outlined),
            onPressed: () => _showAddWorkerDialog(context, ref, currency),
          ),
        ],
      ),
      body: workers.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.engineering_outlined,
                      size: 64, color: AppColors.surfaceContainerHighest),
                  const SizedBox(height: 16),
                  Text('Sin personal registrado',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Registra a tus maestros, albañiles y peones\npara seleccionarlos al instante en tus obras.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.outline,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _showAddWorkerDialog(context, ref, currency),
                    icon: const Icon(Icons.add),
                    label: const Text('Agregar Personal'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryContainer,
                      foregroundColor: AppColors.onPrimaryContainer,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: workers.length,
              itemBuilder: (context, index) {
                final worker = workers[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    border: Border.all(
                      color: AppColors.surfaceContainerHighest.withValues(alpha: 0.5),
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryContainer.withValues(alpha: 0.2),
                        ),
                        child: Center(
                          child: Text(
                            worker.name.isNotEmpty ? worker.name.substring(0, 1).toUpperCase() : 'W',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.primaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(worker.name,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(worker.role,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('$currency ${worker.hourlyRate.toStringAsFixed(2)}',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryContainer,
                            ),
                          ),
                          Text('por hora',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.outline,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                        onPressed: () => ref.read(workersProvider.notifier).deleteWorker(worker.id),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: workers.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => _showAddWorkerDialog(context, ref, currency),
              icon: const Icon(Icons.add),
              label: const Text('Nuevo Trabajador'),
              backgroundColor: AppColors.primaryContainer,
              foregroundColor: AppColors.onPrimaryContainer,
            )
          : null,
    );
  }

  void _showAddWorkerDialog(BuildContext context, WidgetRef ref, String currency) {
    final nameCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    final rateCtrl = TextEditingController();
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
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
                const SizedBox(height: 24),
                Text('Nuevo Trabajador / Cuadrilla',
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: nameCtrl,
                  style: const TextStyle(color: AppColors.onSurface),
                  decoration: InputDecoration(
                    labelText: 'Nombre del Trabajador',
                    hintText: 'Ej. Juan Pérez',
                    prefixIcon: const Icon(Icons.person_outline, size: 20),
                    filled: true,
                    fillColor: AppColors.surfaceContainerLowest,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: roleCtrl,
                  style: const TextStyle(color: AppColors.onSurface),
                  decoration: InputDecoration(
                    labelText: 'Cargo / Especialidad',
                    hintText: 'Ej. Maestro de Obra / Albañil / Peón',
                    prefixIcon: const Icon(Icons.handyman_outlined, size: 20),
                    filled: true,
                    fillColor: AppColors.surfaceContainerLowest,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: rateCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: AppColors.onSurface),
                  decoration: InputDecoration(
                    labelText: 'Tarifa por Hora ($currency)',
                    hintText: 'Ej. 20.00',
                    prefixIcon: const Icon(Icons.attach_money_outlined, size: 20),
                    filled: true,
                    fillColor: AppColors.surfaceContainerLowest,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      final name = nameCtrl.text.trim();
                      final role = roleCtrl.text.trim();
                      final rate = double.tryParse(rateCtrl.text) ?? 0;
                      if (name.isEmpty || role.isEmpty || rate <= 0) return;

                      ref.read(workersProvider.notifier).addWorker(name, role, rate);
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryContainer,
                      foregroundColor: AppColors.onPrimaryContainer,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: const Text('Guardar Trabajador', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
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
