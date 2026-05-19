import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/projects_provider.dart';
import '../../../core/providers/expenses_provider.dart';
import '../../../core/providers/quotes_provider.dart';
import '../../../core/providers/onboarding_provider.dart';
import '../../../core/models/expense.dart';
import '../../../theme/app_colors.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final projects = ref.watch(projectsProvider);
    final expenses = ref.watch(expensesProvider);
    final quotes = ref.watch(quotesProvider);
    final onboarding = ref.watch(onboardingProvider);
    final currency = onboarding.currencySymbol;
    final companyName = onboarding.companyName;
    final primaryColor = theme.colorScheme.primaryContainer;

    // ─── Cálculos globales ───
    final globalBudget = projects.fold(0.0, (sum, p) => sum + p.budget);
    final globalExpenses = expenses.fold(0.0, (sum, e) => sum + e.total);
    final globalBalance = globalBudget - globalExpenses;
    final isGlobalLoss = globalBudget > 0 && globalBalance < 0;

    // Obras en pérdida
    final obrasEnPerdida = projects.where((p) {
      if (p.budget <= 0) return false;
      final gastos = expenses
          .where((e) => e.projectId == p.id)
          .fold(0.0, (sum, e) => sum + e.total);
      return gastos > p.budget;
    }).toList();

    // Últimos 5 gastos
    final recentExpenses = [...expenses]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final last5 = recentExpenses.take(5).toList();

    // Cotizaciones pendientes
    final pendingQuotes = quotes.where((q) => q.status == 'Pendiente').toList();

    // Fecha
    final now = DateTime.now();
    final months = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    final dateStr = '${now.day} de ${months[now.month - 1]}, ${now.year}';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppColors.paddingPage),
          children: [
            // ─── 1. Header ───
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        companyName.isNotEmpty ? 'Hola, $companyName' : 'ObrasCheck',
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 26,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateStr,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppColors.radiusSm),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.settings_outlined, size: 18),
                    color: AppColors.onSurfaceVariant,
                    onPressed: () {},
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // ─── 2. Tarjeta de Resumen Global ───
            Container(
              padding: const EdgeInsets.all(AppColors.paddingPage),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(AppColors.radiusXl),
              ),
              child: Column(
                children: [
                  // Balance principal
                  Text(
                    'BALANCE GENERAL',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white70,
                      letterSpacing: 2.0,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$currency ${globalBalance.toStringAsFixed(2)}',
                    style: theme.textTheme.displayLarge?.copyWith(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  if (globalBudget > 0) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: (isGlobalLoss ? AppColors.error : AppColors.success),
                        borderRadius: BorderRadius.circular(AppColors.radiusSm),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isGlobalLoss ? Icons.trending_down_rounded : Icons.trending_up_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isGlobalLoss ? 'EN PÉRDIDA' : 'CON GANANCIA',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  const Divider(color: Colors.white24, height: 1),
                  const SizedBox(height: 16),
                  // Fila de métricas
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Text('PRESUPUESTOS',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white70, fontSize: 9, letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('$currency ${globalBudget.toStringAsFixed(0)}',
                              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 36, color: Colors.white24),
                      Expanded(
                        child: Column(
                          children: [
                            Text('GASTADO',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white70, fontSize: 9, letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('$currency ${globalExpenses.toStringAsFixed(0)}',
                              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 36, color: Colors.white24),
                      Expanded(
                        child: Column(
                          children: [
                            Text('OBRAS',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white70, fontSize: 9, letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('${projects.length}',
                              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ─── 3. Accesos Rápidos ───
            Row(
              children: [
                Expanded(
                  child: _QuickActionButton(
                    icon: Icons.add_circle_outline_rounded,
                    label: 'Registrar\nGasto',
                    color: primaryColor,
                    onTap: () => _showQuickExpense(context, ref, projects, currency),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickActionButton(
                    icon: Icons.description_outlined,
                    label: 'Nueva\nCotización',
                    color: AppColors.quoteAccent,
                    onTap: () => context.push('/home/create-quote'),
                  ),
                ),
              ],
            ),

            // ─── 4. Obras en Pérdida ───
            if (obrasEnPerdida.isNotEmpty) ...[
              const SizedBox(height: 28),
              _SectionHeader(title: '⚠️ OBRAS QUE NECESITAN ATENCIÓN', color: AppColors.error),
              const SizedBox(height: 12),
              ...obrasEnPerdida.map((project) {
                final gastos = expenses
                    .where((e) => e.projectId == project.id)
                    .fold(0.0, (sum, e) => sum + e.total);
                final perdida = gastos - project.budget;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppColors.radiusMd),
                    onTap: () => context.go('/projects/workspace/${project.id}'),
                    child: Container(
                      padding: const EdgeInsets.all(AppColors.paddingCard),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.05),
                        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
                        borderRadius: BorderRadius.circular(AppColors.radiusMd),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              project.name,
                              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '-$currency ${perdida.toStringAsFixed(0)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.error,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],

            // ─── 5. Cotizaciones Pendientes ───
            if (pendingQuotes.isNotEmpty) ...[
              const SizedBox(height: 28),
              _SectionHeader(title: 'COTIZACIONES PENDIENTES', color: AppColors.quoteAccent),
              const SizedBox(height: 12),
              ...pendingQuotes.take(3).map((quote) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(AppColors.paddingCard),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(AppColors.radiusMd),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.description_outlined, color: AppColors.quoteAccent, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                quote.projectName,
                                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                quote.clientName,
                                style: theme.textTheme.bodySmall?.copyWith(color: AppColors.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '$currency ${quote.total.toStringAsFixed(0)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.quoteAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],

            // ─── 6. Actividad Reciente ───
            if (last5.isNotEmpty) ...[
              const SizedBox(height: 28),
              _SectionHeader(title: 'ACTIVIDAD RECIENTE', color: AppColors.onSurfaceVariant),
              const SizedBox(height: 12),
              ...last5.map((exp) {
                final project = projects.firstWhere(
                  (p) => p.id == exp.projectId,
                  orElse: () => Project(id: '', name: '—', status: ''),
                );
                final isMat = exp.type == ExpenseType.material;
                final color = isMat ? AppColors.materialAccent : AppColors.laborAccent;
                final icon = isMat ? Icons.view_in_ar : Icons.engineering;

                final diff = DateTime.now().difference(exp.createdAt);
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
                    padding: const EdgeInsets.all(AppColors.paddingCard),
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
                                exp.description,
                                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                project.name,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                  fontSize: 11,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '$currency ${exp.total.toStringAsFixed(2)}',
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
              }),
            ],

            // ─── Footer: enlaces rápidos ───
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: _LinkCard(
                    icon: Icons.assessment_outlined,
                    label: 'Reportes',
                    onTap: () => context.push('/reports'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _LinkCard(
                    icon: Icons.request_quote_outlined,
                    label: 'Cotizaciones',
                    onTap: () => context.push('/quotes'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _showQuickExpense(BuildContext context, WidgetRef ref, List<Project> projects, String currency) {
    if (projects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Primero crea una obra en la pestaña "Mis Obras"')),
      );
      return;
    }

    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            border: const Border(top: BorderSide(color: AppColors.border, width: 2)),
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppColors.radiusXl)),
          ),
          padding: const EdgeInsets.all(AppColors.paddingPage),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.onSurfaceVariant.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '¿En qué obra?',
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              ...projects.map((p) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppColors.radiusMd),
                    onTap: () {
                      Navigator.pop(ctx);
                      _showTypeChoice(context, p.id);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(AppColors.paddingCard),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(AppColors.radiusMd),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.construction, size: 20, color: AppColors.onSurfaceVariant),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              p.name,
                              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          const Icon(Icons.chevron_right, size: 20, color: AppColors.outline),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _showTypeChoice(BuildContext context, String projectId) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            border: const Border(top: BorderSide(color: AppColors.border, width: 2)),
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppColors.radiusXl)),
          ),
          padding: const EdgeInsets.all(AppColors.paddingPage),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.onSurfaceVariant.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('¿Qué tipo de gasto?',
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _TypeCard(
                      icon: Icons.view_in_ar,
                      label: 'Material',
                      color: AppColors.materialAccent,
                      onTap: () {
                        Navigator.pop(ctx);
                        context.push('/projects/workspace/$projectId/add-material');
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TypeCard(
                      icon: Icons.engineering,
                      label: 'Mano de Obra',
                      color: AppColors.laborAccent,
                      onTap: () {
                        Navigator.pop(ctx);
                        context.push('/projects/workspace/$projectId/add-labor');
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
            ],
          ),
        );
      },
    );
  }
}

// ─── Private Widgets ───

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border, width: 1.5),
            borderRadius: BorderRadius.circular(AppColors.radiusMd),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                    height: 1.3,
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

class _SectionHeader extends StatelessWidget {
  final String title;
  final Color color;

  const _SectionHeader({required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                letterSpacing: 1.5,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        Container(height: 1, color: AppColors.border),
      ],
    );
  }
}

class _LinkCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _LinkCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppColors.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppColors.radiusMd),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: AppColors.onSurfaceVariant),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _TypeCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppColors.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 28),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border, width: 1.5),
            borderRadius: BorderRadius.circular(AppColors.radiusMd),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 12),
              Text(
                label,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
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
