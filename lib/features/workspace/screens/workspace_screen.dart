import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../theme/app_colors.dart';
import '../../../core/providers/projects_provider.dart';
import '../../../core/providers/expenses_provider.dart';
import '../../../core/providers/onboarding_provider.dart';
import '../../../core/models/expense.dart';
import '../../pdf_generator/widgets/document_selection_sheet.dart';

class WorkspaceScreen extends ConsumerWidget {
  final String id;
  const WorkspaceScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final project = ref.watch(projectsProvider.notifier).getProjectById(id);
    final projectName = project?.name ?? 'Obra Desconocida';
    final companyName = ref.watch(onboardingProvider).companyName;
    final currency = ref.watch(onboardingProvider).currencySymbol;
    final primaryColor = theme.colorScheme.primaryContainer;

    final budget = project?.budget ?? 0.0;
    final clientName = project?.clientName;

    // Gastos
    final allExpenses = ref.watch(expensesProvider);
    final projectExpenses = allExpenses
        .where((e) => e.projectId == id)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final projectTotal = projectExpenses.fold(0.0, (sum, e) => sum + e.total);
    final profitMargin = budget - projectTotal;
    final isLoss = budget > 0 && profitMargin < 0;

    // Gastos de hoy
    final now = DateTime.now();
    final todayExpenses = projectExpenses.where((e) {
      return e.createdAt.year == now.year &&
          e.createdAt.month == now.month &&
          e.createdAt.day == now.day;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ─── Header ───
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppColors.paddingPage, 16, AppColors.paddingPage, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppColors.radiusSm),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(Icons.arrow_back, color: AppColors.onSurface, size: 20),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          projectName,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (clientName != null && clientName.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            clientName,
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.onSurfaceVariant),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ] else if (companyName.isNotEmpty) ...[
                          Text(
                            companyName,
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.onSurfaceVariant),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Menu de opciones secundarias
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: AppColors.onSurfaceVariant),
                    color: AppColors.background,
                    onSelected: (value) {
                      switch (value) {
                        case 'history':
                          context.push('/projects/workspace/$id/history');
                          break;
                        case 'summary':
                          context.push('/projects/workspace/$id/summary');
                          break;
                        case 'quote':
                          context.push('/projects/workspace/$id/create-quote');
                          break;
                      }
                    },
                    itemBuilder: (ctx) => [
                      const PopupMenuItem(
                        value: 'history',
                        child: Row(
                          children: [
                            Icon(Icons.receipt_long_outlined, size: 18, color: AppColors.onSurfaceVariant),
                            SizedBox(width: 12),
                            Text('Historial completo'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'summary',
                        child: Row(
                          children: [
                            Icon(Icons.assessment_outlined, size: 18, color: AppColors.onSurfaceVariant),
                            SizedBox(width: 12),
                            Text('Resumen detallado'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'quote',
                        child: Row(
                          children: [
                            Icon(Icons.description_outlined, size: 18, color: AppColors.onSurfaceVariant),
                            SizedBox(width: 12),
                            Text('Generar cotización'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ─── Scrollable Content ───
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppColors.paddingPage),
                children: [
                  // ─── Panel Financiero ───
                  if (budget > 0)
                    _FinancialPanel(
                      budget: budget,
                      spent: projectTotal,
                      margin: profitMargin,
                      isLoss: isLoss,
                      currency: currency,
                      primaryColor: primaryColor,
                    )
                  else if (projectTotal > 0)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppColors.paddingCard),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(AppColors.radiusMd),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Gasto acumulado',
                            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant),
                          ),
                          Text('$currency ${projectTotal.toStringAsFixed(2)}',
                            style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w700, color: primaryColor),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 24),

                  // ─── Botones de Acción (directos, sin bottom sheet) ───
                  Row(
                    children: [
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.view_in_ar,
                          label: '+ Material',
                          color: AppColors.materialAccent,
                          onTap: () => context.push('/projects/workspace/$id/add-material'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.engineering,
                          label: '+ Mano de Obra',
                          color: AppColors.laborAccent,
                          onTap: () => context.push('/projects/workspace/$id/add-labor'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // ─── Sección "Hoy" ───
                  Text(
                    'HOY',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.onSurfaceVariant,
                      letterSpacing: 2.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (todayExpenses.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(AppColors.radiusMd),
                      ),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.wb_sunny_outlined, size: 28, color: AppColors.outline.withValues(alpha: 0.5)),
                            const SizedBox(height: 8),
                            Text(
                              'Sin actividad hoy',
                              style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.outline),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...todayExpenses.map((exp) => _InlineExpenseTile(
                          expense: exp,
                          currency: currency,
                        )),

                  // ─── Gastos anteriores (compact) ───
                  if (projectExpenses.length > todayExpenses.length) ...[
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'ANTERIORES',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.onSurfaceVariant,
                            letterSpacing: 2.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.push('/projects/workspace/$id/history'),
                          child: Text(
                            'Ver todo →',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...projectExpenses
                        .where((e) => !todayExpenses.contains(e))
                        .take(3)
                        .map((exp) => _InlineExpenseTile(
                              expense: exp,
                              currency: currency,
                            )),
                  ],

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            isScrollControlled: true,
            builder: (_) => DocumentSelectionSheet(projectId: id),
          );
        },
        icon: const Icon(Icons.picture_as_pdf_outlined),
        label: const Text('Generar Documento', style: TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: AppColors.primaryContainer,
        foregroundColor: Colors.white,
      ),
    );
  }
}

// ─── Panel Financiero ───
class _FinancialPanel extends StatelessWidget {
  final double budget, spent, margin;
  final bool isLoss;
  final String currency;
  final Color primaryColor;

  const _FinancialPanel({
    required this.budget,
    required this.spent,
    required this.margin,
    required this.isLoss,
    required this.currency,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppColors.paddingPage),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppColors.radiusXl),
        border: Border.all(
          color: isLoss
              ? AppColors.error.withValues(alpha: 0.4)
              : primaryColor.withValues(alpha: 0.25),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          // Presupuesto vs Gasto
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('PRESUPUESTO',
                      style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.outline, letterSpacing: 1.2, fontSize: 10),
                    ),
                    const SizedBox(height: 4),
                    Text('$currency ${budget.toStringAsFixed(0)}',
                      style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700, fontSize: 18),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 36, color: AppColors.border),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('GASTADO',
                      style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.outline, letterSpacing: 1.2, fontSize: 10),
                    ),
                    const SizedBox(height: 4),
                    Text('$currency ${spent.toStringAsFixed(0)}',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: (spent / budget).clamp(0.0, 1.0),
              backgroundColor: AppColors.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                isLoss ? AppColors.error : primaryColor,
              ),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 16),
          // Margen
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('MARGEN',
                    style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.outline, letterSpacing: 1.2, fontSize: 10),
                  ),
                  const SizedBox(height: 4),
                  Text('$currency ${margin.toStringAsFixed(0)}',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                      color: isLoss ? AppColors.error : AppColors.primaryContainer,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: (isLoss ? AppColors.error : AppColors.primaryContainer).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppColors.radiusSm),
                ),
                child: Row(
                  children: [
                    Icon(
                      isLoss ? Icons.trending_down_rounded : Icons.trending_up_rounded,
                      size: 16,
                      color: isLoss ? AppColors.error : AppColors.success,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isLoss ? 'PÉRDIDA' : 'GANANCIA',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isLoss ? AppColors.error : AppColors.primaryContainer,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Botón de Acción Directo ───
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border, width: 1.5),
            borderRadius: BorderRadius.circular(AppColors.radiusMd),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Mini Expense Tile (inline) ───
class _InlineExpenseTile extends StatelessWidget {
  final Expense expense;
  final String currency;

  const _InlineExpenseTile({required this.expense, required this.currency});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMat = expense.type == ExpenseType.material;
    final color = isMat ? AppColors.materialAccent : AppColors.laborAccent;
    final icon = isMat ? Icons.view_in_ar : Icons.engineering;

    final diff = DateTime.now().difference(expense.createdAt);
    String timeAgo;
    if (diff.inMinutes < 1) {
      timeAgo = 'Ahora';
    } else if (diff.inHours < 1) {
      timeAgo = '${diff.inMinutes}m';
    } else if (diff.inDays < 1) {
      timeAgo = '${diff.inHours}h';
    } else {
      timeAgo = '${diff.inDays}d';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppColors.radiusMd),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.description,
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (!isMat && expense.workerName != null)
                    Text(
                      '${expense.workerName} • ${expense.hours?.toStringAsFixed(1) ?? "0"}h',
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurfaceVariant, fontSize: 11),
                    )
                  else if (isMat)
                    Text(
                      '${expense.quantity.toStringAsFixed(0)} × $currency ${expense.unitPrice.toStringAsFixed(2)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurfaceVariant, fontSize: 11),
                    ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$currency ${expense.total.toStringAsFixed(2)}',
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  timeAgo,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.outline,
                    fontWeight: FontWeight.w400,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
