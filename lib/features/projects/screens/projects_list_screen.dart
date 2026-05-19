import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/project_card.dart';
import '../../../core/providers/projects_provider.dart';
import '../../../core/providers/expenses_provider.dart';
import '../../../core/providers/onboarding_provider.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../theme/app_colors.dart';

class ProjectsListScreen extends ConsumerWidget {
  const ProjectsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider);
    final expenses = ref.watch(expensesProvider);
    final currency = ref.watch(onboardingProvider).currencySymbol;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Obras'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppColors.paddingPage),
        child: projects.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.construction_outlined,
                        size: 64, color: AppColors.surfaceContainerHighest),
                    const SizedBox(height: 16),
                    Text(
                      'Sin obras registradas',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Crea tu primera obra para\nempezar a controlar gastos.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.outline,
                          ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => _showCreateProjectSheet(context, ref),
                      icon: const Icon(Icons.add, size: 20),
                      label: const Text('Crear Obra'),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                itemCount: projects.length,
                itemBuilder: (context, index) {
                  final project = projects[index];

                  // Calcular gasto y último gasto para esta obra
                  final projectExpenses = expenses
                      .where((e) => e.projectId == project.id)
                      .toList()
                    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
                  final totalGasto = projectExpenses.fold(0.0, (sum, e) => sum + e.total);
                  final lastExpense = projectExpenses.isNotEmpty ? projectExpenses.first : null;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ProjectCard(
                      title: project.name,
                      status: project.status,
                      budget: project.budget,
                      totalSpent: totalGasto,
                      clientName: project.clientName,
                      lastExpenseDesc: lastExpense?.description,
                      lastExpenseTime: lastExpense?.createdAt,
                      currencySymbol: currency,
                      onTap: () => context.go('/projects/workspace/${project.id}'),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: projects.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => _showCreateProjectSheet(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('Nueva Obra'),
            )
          : null,
    );
  }

  void _showCreateProjectSheet(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final budgetCtrl = TextEditingController();
    final clientCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    DateTime? selectedDate = DateTime.now();

    final currency = ref.read(onboardingProvider).currencySymbol;

    AppBottomSheet.show(
      context,
      title: 'Crear Nueva Obra',
      subtitle: 'Ingresa los datos iniciales para configurar el presupuesto base.',
      child: StatefulBuilder(
        builder: (ctx, setStateModal) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: nameCtrl,
                label: 'Nombre del Proyecto *',
                hint: 'Ej. Edificio Las Camelias',
                prefixIcon: Icons.apartment_outlined,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: budgetCtrl,
                label: 'Presupuesto Base ($currency) *',
                hint: 'Monto cobrado al cliente',
                prefixIcon: Icons.monetization_on_outlined,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: clientCtrl,
                label: 'Nombre del Cliente',
                hint: 'Ej. Inmobiliaria XYZ',
                prefixIcon: Icons.person_outline,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: addressCtrl,
                label: 'Dirección de la Obra',
                hint: 'Ej. Av. Principal 456',
                prefixIcon: Icons.location_on_outlined,
              ),
              const SizedBox(height: 16),
              // Date Picker
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: ctx,
                    initialDate: selectedDate ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2035),
                  );
                  if (date != null) {
                    setStateModal(() => selectedDate = date);
                  }
                },
                borderRadius: BorderRadius.circular(AppColors.radiusMd),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    border: Border.all(color: AppColors.surfaceContainerHighest.withValues(alpha: 0.5)),
                    borderRadius: BorderRadius.circular(AppColors.radiusMd),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 20, color: AppColors.outline),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Fecha de Inicio',
                              style: Theme.of(ctx).textTheme.labelSmall?.copyWith(color: AppColors.outline),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              selectedDate != null
                                  ? '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}'
                                  : 'Seleccionar fecha',
                              style: Theme.of(ctx).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    final name = nameCtrl.text.trim();
                    final budget = double.tryParse(budgetCtrl.text) ?? 0.0;
                    final client = clientCtrl.text.trim();
                    final address = addressCtrl.text.trim();

                    if (name.isEmpty) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(content: Text('El nombre del proyecto es obligatorio')),
                      );
                      return;
                    }

                    ref.read(projectsProvider.notifier).addProject(
                      name,
                      budget: budget,
                      clientName: client.isNotEmpty ? client : null,
                      address: address.isNotEmpty ? address : null,
                      startDate: selectedDate,
                    );

                    Navigator.pop(ctx);
                  },
                  child: const Text('CREAR PROYECTO',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
