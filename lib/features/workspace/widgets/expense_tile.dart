import 'package:flutter/material.dart';
import '../../../core/models/expense.dart';
import '../../../theme/app_colors.dart';

class ExpenseTile extends StatelessWidget {
  final Expense expense;
  final String currencySymbol;
  final VoidCallback? onDelete;

  const ExpenseTile({
    super.key,
    required this.expense,
    required this.currencySymbol,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMaterial = expense.type == ExpenseType.material;
    final color = isMaterial ? const Color(0xFF0891B2) : const Color(0xFF1B9E4B);
    final icon = isMaterial ? Icons.view_in_ar : Icons.engineering;

    // Format date
    final now = DateTime.now();
    final diff = now.difference(expense.createdAt);
    String timeAgo;
    if (diff.inMinutes < 1) {
      timeAgo = 'Ahora';
    } else if (diff.inHours < 1) {
      timeAgo = 'Hace ${diff.inMinutes}m';
    } else if (diff.inDays < 1) {
      timeAgo = 'Hace ${diff.inHours}h';
    } else {
      timeAgo = 'Hace ${diff.inDays}d';
    }

    return Dismissible(
      key: Key(expense.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(AppColors.radiusMd),
        ),
        child: const Icon(Icons.delete_outline, color: AppColors.error),
      ),
      onDismissed: (_) => onDelete?.call(),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.background,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppColors.radiusMd),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppColors.radiusSm),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.description,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isMaterial
                        ? '${expense.quantity.toStringAsFixed(0)} × $currencySymbol ${expense.unitPrice.toStringAsFixed(2)}'
                        : '${expense.workerName ?? "Trabajador"} • ${expense.hours?.toStringAsFixed(1) ?? "0"}h',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            // Amount + time
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$currencySymbol ${expense.total.toStringAsFixed(2)}',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  timeAgo,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.outline,
                    fontWeight: FontWeight.w400,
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
