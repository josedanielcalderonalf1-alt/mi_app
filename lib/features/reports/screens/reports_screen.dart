import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/expenses_provider.dart';
import '../../../core/providers/projects_provider.dart';
import '../../../core/providers/onboarding_provider.dart';
import '../../../theme/app_colors.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final projects = ref.watch(projectsProvider);
    final expenses = ref.watch(expensesProvider);
    final currency = ref.watch(onboardingProvider).currencySymbol;

    // Calcular totales globales
    final globalExpenses = expenses.fold(0.0, (sum, e) => sum + e.total);
    final globalBudget = projects.fold(0.0, (sum, p) => sum + p.budget);
    final globalProfit = globalBudget - globalExpenses;
    final isGlobalLoss = globalBudget > 0 && globalProfit < 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes Financieros'),
      ),
      body: projects.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assessment_outlined,
                      size: 64, color: AppColors.surfaceContainerHighest),
                  const SizedBox(height: 16),
                  Text('Sin datos para reportar',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // ─── Resumen Global ───
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isGlobalLoss ? AppColors.error.withValues(alpha: 0.08) : theme.colorScheme.primaryContainer.withValues(alpha: 0.08),
                    border: Border.all(
                      color: isGlobalLoss ? AppColors.error.withValues(alpha: 0.2) : theme.colorScheme.primaryContainer.withValues(alpha: 0.2),
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Text('GASTO GLOBAL ACUMULADO',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.outline,
                          letterSpacing: 2.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$currency ${globalExpenses.toStringAsFixed(2)}',
                        style: theme.textTheme.displayLarge?.copyWith(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (globalBudget > 0) ...[
                        const Divider(color: AppColors.surfaceContainerHighest),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('PRESUPUESTO TOTAL', style: theme.textTheme.labelSmall?.copyWith(color: AppColors.outline, fontSize: 10)),
                                const SizedBox(height: 2),
                                Text('$currency ${globalBudget.toStringAsFixed(2)}', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('BALANCE GENERAL', style: theme.textTheme.labelSmall?.copyWith(color: AppColors.outline, fontSize: 10)),
                                const SizedBox(height: 2),
                                Text('$currency ${globalProfit.toStringAsFixed(2)}', 
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w800, 
                                    color: isGlobalLoss ? AppColors.error : const Color(0xFF1B9E4B),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                      Text(
                        '${projects.length} obra${projects.length == 1 ? "" : "s"} • ${expenses.length} registro${expenses.length == 1 ? "" : "s"}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // ─── Header ───
                Text('DESGLOSE Y SALUD POR OBRA',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.outline,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: 16),

                // ─── Cards por proyecto ───
                ...projects.map((project) {
                  final matTotal = ref.read(expensesProvider.notifier)
                      .getMaterialTotalByProject(project.id);
                  final labTotal = ref.read(expensesProvider.notifier)
                      .getLaborTotalByProject(project.id);
                  final projTotal = matTotal + labTotal;
                  final projExpCount = ref.read(expensesProvider.notifier)
                      .getByProject(project.id).length;

                  final budget = project.budget;
                  final profitMargin = budget - projTotal;
                  final isLoss = budget > 0 && profitMargin < 0;

                  // Porcentaje del presupuesto asignado o del global
                  final pct = budget > 0
                      ? (projTotal / budget * 100)
                      : (globalExpenses > 0 ? (projTotal / globalExpenses * 100) : 0.0);

                  final barValue = (pct / 100).clamp(0.0, 1.0);
                  final barColor = isLoss 
                      ? AppColors.error 
                      : theme.colorScheme.primaryContainer;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      border: Border.all(
                        color: isLoss ? AppColors.error.withValues(alpha: 0.4) : AppColors.surfaceContainerHighest.withValues(alpha: 0.5),
                        width: isLoss ? 1.5 : 1.0,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: isLoss ? [
                        BoxShadow(color: AppColors.error.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 4))
                      ] : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Nombre + total
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(project.name,
                                    style: theme.textTheme.headlineMedium?.copyWith(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (project.clientName != null && project.clientName!.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text('Cliente: ${project.clientName}',
                                      style: theme.textTheme.bodySmall?.copyWith(color: AppColors.onSurfaceVariant),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('$currency ${projTotal.toStringAsFixed(2)}',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: isLoss ? AppColors.error : AppColors.onSurface,
                                  ),
                                ),
                                Text('Gasto Total', style: theme.textTheme.labelSmall?.copyWith(color: AppColors.outline, fontSize: 10)),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Barra de progreso
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: barValue,
                                  backgroundColor: AppColors.surfaceContainerHighest,
                                  valueColor: AlwaysStoppedAnimation<Color>(barColor),
                                  minHeight: 8,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text('${pct.toStringAsFixed(0)}%',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isLoss ? AppColors.error : AppColors.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),

                        if (budget > 0) ...[
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Presupuesto: $currency ${budget.toStringAsFixed(2)}',
                                style: theme.textTheme.bodySmall?.copyWith(color: AppColors.outline),
                              ),
                              Text(isLoss ? 'Pérdida: $currency ${profitMargin.abs().toStringAsFixed(2)}' : 'Margen: $currency ${profitMargin.toStringAsFixed(2)}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isLoss ? AppColors.error : const Color(0xFF1B9E4B),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],

                        const SizedBox(height: 16),
                        const Divider(color: AppColors.surfaceContainerHighest),
                        const SizedBox(height: 12),

                        // Desglose
                        Row(
                          children: [
                            _MiniStat(
                              icon: Icons.view_in_ar,
                              label: 'Materiales',
                              value: '$currency ${matTotal.toStringAsFixed(2)}',
                              color: const Color(0xFF0891B2),
                            ),
                            const SizedBox(width: 24),
                            _MiniStat(
                              icon: Icons.engineering,
                              label: 'Mano de Obra',
                              value: '$currency ${labTotal.toStringAsFixed(2)}',
                              color: const Color(0xFF1B9E4B),
                            ),
                            const Spacer(),
                            Text('$projExpCount reg.',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.outline,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MiniStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
