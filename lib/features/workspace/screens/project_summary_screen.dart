import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../theme/app_colors.dart';
import '../../../core/providers/expenses_provider.dart';
import '../../../core/providers/onboarding_provider.dart';
import '../../../core/providers/projects_provider.dart';
import '../widgets/summary_cards.dart';

class ProjectSummaryScreen extends ConsumerWidget {
  final String projectId;
  const ProjectSummaryScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final project = ref.watch(projectsProvider.notifier).getProjectById(projectId);
    final currency = ref.watch(onboardingProvider).currencySymbol;
    final allExpenses = ref.watch(expensesProvider);

    final projectExpenses = allExpenses.where((e) => e.projectId == projectId).toList();
    final materialTotal = ref.read(expensesProvider.notifier).getMaterialTotalByProject(projectId);
    final laborTotal = ref.read(expensesProvider.notifier).getLaborTotalByProject(projectId);
    final total = materialTotal + laborTotal;
    final materialCount = ref.read(expensesProvider.notifier).getMaterialsByProject(projectId).length;
    final laborCount = ref.read(expensesProvider.notifier).getLaborByProject(projectId).length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(project?.name ?? 'Resumen'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Tarjetas de Resumen ───
            SummaryCards(
              totalExpenses: total,
              materialTotal: materialTotal,
              laborTotal: laborTotal,
              budget: project?.budget ?? 0.0,
              currencySymbol: currency,
            ),
            const SizedBox(height: 32),

            // ─── Estadísticas ───
            Text('ESTADÍSTICAS',
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.outline, letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 16),

            // Materiales vs Mano de obra — barra visual
            if (total > 0) ...[
              _PercentageBar(
                label1: 'Materiales',
                label2: 'Mano de Obra',
                value1: materialTotal,
                value2: laborTotal,
                color1: const Color(0xFF0891B2),
                color2: const Color(0xFF1B9E4B),
                currency: currency,
              ),
              const SizedBox(height: 24),
            ],

            // Stats grid
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Registros',
                    value: '${projectExpenses.length}',
                    icon: Icons.receipt_long,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Materiales',
                    value: '$materialCount',
                    icon: Icons.view_in_ar,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Trabajadores',
                    value: '$laborCount',
                    icon: Icons.engineering,
                  ),
                ),
              ],
            ),

            if (projectExpenses.isEmpty) ...[
              const SizedBox(height: 48),
              Center(
                child: Text('Registra gastos para ver el resumen.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.outline,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: AppColors.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(value,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.outline,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _PercentageBar extends StatelessWidget {
  final String label1, label2;
  final double value1, value2;
  final Color color1, color2;
  final String currency;

  const _PercentageBar({
    required this.label1,
    required this.label2,
    required this.value1,
    required this.value2,
    required this.color1,
    required this.color2,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = value1 + value2;
    final pct1 = total > 0 ? value1 / total : 0.5;

    return Column(
      children: [
        // Barra
        ClipRRect(
          borderRadius: BorderRadius.circular(AppColors.radiusSm),
          child: SizedBox(
            height: 12,
            child: Row(
              children: [
                Expanded(
                  flex: (pct1 * 100).round(),
                  child: Container(color: color1),
                ),
                Expanded(
                  flex: ((1 - pct1) * 100).round(),
                  child: Container(color: color2),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Labels
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(width: 10, height: 10,
                  decoration: BoxDecoration(
                    color: color1,
                    borderRadius: BorderRadius.circular(2),
                  )),
                const SizedBox(width: 8),
                Text('$label1: $currency ${value1.toStringAsFixed(2)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant, fontSize: 12,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Container(width: 10, height: 10,
                  decoration: BoxDecoration(
                    color: color2,
                    borderRadius: BorderRadius.circular(2),
                  )),
                const SizedBox(width: 8),
                Text('$label2: $currency ${value2.toStringAsFixed(2)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant, fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
