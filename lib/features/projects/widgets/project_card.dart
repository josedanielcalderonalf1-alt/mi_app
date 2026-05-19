import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

class ProjectCard extends StatelessWidget {
  final String title;
  final String status;
  final double budget;
  final double totalSpent;
  final String? clientName;
  final String? lastExpenseDesc;
  final DateTime? lastExpenseTime;
  final String currencySymbol;
  final VoidCallback onTap;

  const ProjectCard({
    super.key,
    required this.title,
    required this.status,
    required this.budget,
    this.totalSpent = 0.0,
    this.clientName,
    this.lastExpenseDesc,
    this.lastExpenseTime,
    required this.currencySymbol,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final margin = budget - totalSpent;
    final isLoss = budget > 0 && margin < 0;
    final progress = budget > 0 ? (totalSpent / budget).clamp(0.0, 1.0) : 0.0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppColors.radiusMd),
      child: Container(
        padding: const EdgeInsets.all(AppColors.paddingCard + 4),
        decoration: BoxDecoration(
          color: isLoss
              ? AppColors.error.withValues(alpha: 0.04)
              : AppColors.background,
          border: Border.all(
            color: isLoss ? AppColors.error.withValues(alpha: 0.5) : AppColors.border,
            width: isLoss ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(AppColors.radiusMd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Fila superior: nombre + badge margen ───
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (clientName != null && clientName!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.person_outline, size: 13, color: AppColors.onSurfaceVariant),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                clientName!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (budget > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: isLoss
                          ? AppColors.error.withValues(alpha: 0.1)
                          : AppColors.primaryContainer.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppColors.radiusSm),
                    ),
                    child: Text(
                      isLoss
                          ? '-$currencySymbol ${margin.abs().toStringAsFixed(0)}'
                          : '+$currencySymbol ${margin.toStringAsFixed(0)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isLoss ? AppColors.error : AppColors.primaryContainer,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppColors.radiusSm),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.primaryContainer,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                  ),
              ],
            ),

            // ─── Barra de progreso presupuesto ───
            if (budget > 0) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: AppColors.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isLoss ? AppColors.error : AppColors.primaryContainer,
                        ),
                        minHeight: 6,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${(progress * 100).toStringAsFixed(0)}%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isLoss ? AppColors.error : AppColors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Gastado: $currencySymbol ${totalSpent.toStringAsFixed(0)}',
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.outline, fontSize: 11),
                  ),
                  Text(
                    'Presup: $currencySymbol ${budget.toStringAsFixed(0)}',
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.outline, fontSize: 11),
                  ),
                ],
              ),
            ],

            // ─── Último gasto ───
            if (lastExpenseDesc != null && lastExpenseTime != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.access_time, size: 12, color: AppColors.outline),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${_timeAgo(lastExpenseTime!)}: $lastExpenseDesc',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.outline,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Ahora';
    if (diff.inHours < 1) return 'Hace ${diff.inMinutes}m';
    if (diff.inDays < 1) return 'Hace ${diff.inHours}h';
    return 'Hace ${diff.inDays}d';
  }
}
