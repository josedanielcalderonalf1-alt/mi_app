import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/expense.dart';
import '../../../core/providers/expenses_provider.dart';
import '../../../core/providers/projects_provider.dart';
import '../../../core/providers/onboarding_provider.dart';
import '../../../theme/app_colors.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final expenses = ref.watch(expensesProvider);
    final projects = ref.watch(projectsProvider);
    final currency = ref.watch(onboardingProvider).currencySymbol;

    // Solo materiales, ordenados por más recientes
    final materials = expenses
        .where((e) => e.type == ExpenseType.material)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario'),
      ),
      body: materials.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined,
                      size: 64, color: AppColors.surfaceContainerHighest),
                  const SizedBox(height: 16),
                  Text('Sin materiales registrados',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Registra materiales en tus obras\npara verlos aquí.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.outline,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: materials.length,
              itemBuilder: (context, index) {
                final mat = materials[index];
                // Buscar nombre del proyecto
                final project = projects.firstWhere(
                  (p) => p.id == mat.projectId,
                  orElse: () => Project(id: '', name: 'Desconocido', status: ''),
                );

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    border: Border.all(
                      color: AppColors.surfaceContainerHighest.withValues(alpha: 0.5),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF0891B2).withValues(alpha: 0.12),
                        ),
                        child: const Icon(Icons.view_in_ar,
                            size: 20, color: Color(0xFF0891B2)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(mat.description,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${project.name} • ${mat.quantity.toStringAsFixed(0)} uds',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.onSurfaceVariant, fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text('$currency ${mat.total.toStringAsFixed(2)}',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
