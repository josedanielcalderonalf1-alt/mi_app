import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

class SummaryCards extends StatelessWidget {
  final double totalExpenses;
  final double materialTotal;
  final double laborTotal;
  final double budget;
  final String currencySymbol;

  const SummaryCards({
    super.key,
    required this.totalExpenses,
    required this.materialTotal,
    required this.laborTotal,
    this.budget = 0.0,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primaryContainer;

    if (budget > 0) {
      final profitMargin = budget - totalExpenses;
      final isLoss = profitMargin < 0;

      return Column(
        children: [
          // Tarjeta de Presupuesto Base vs Gasto Total
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.background,
              border: Border.all(
                color: isLoss ? AppColors.error : AppColors.border,
                width: isLoss ? 1.5 : 1,
              ),
              borderRadius: BorderRadius.circular(AppColors.radiusMd),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PRESUPUESTO BASE',
                          style: theme.textTheme.labelSmall?.copyWith(color: AppColors.outline, letterSpacing: 1.5, fontSize: 10),
                        ),
                        const SizedBox(height: 4),
                        Text('$currencySymbol ${budget.toStringAsFixed(2)}',
                          style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700, fontSize: 20),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('GASTO TOTAL',
                          style: theme.textTheme.labelSmall?.copyWith(color: AppColors.outline, letterSpacing: 1.5, fontSize: 10),
                        ),
                        const SizedBox(height: 4),
                        Text('$currencySymbol ${totalExpenses.toStringAsFixed(2)}',
                          style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700, fontSize: 20, color: AppColors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(color: AppColors.border, height: 1),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('MARGEN DE GANANCIA',
                      style: theme.textTheme.labelSmall?.copyWith(color: AppColors.outline, letterSpacing: 1.5, fontSize: 10),
                    ),
                    Text('$currencySymbol ${profitMargin.toStringAsFixed(2)}',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        color: isLoss ? AppColors.error : AppColors.primaryContainer,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Row de Materiales vs Mano de obra
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  label: 'MATERIALES',
                  value: '$currencySymbol ${materialTotal.toStringAsFixed(2)}',
                  color: AppColors.materialAccent,
                  icon: Icons.view_in_ar,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryCard(
                  label: 'MANO DE OBRA',
                  value: '$currencySymbol ${laborTotal.toStringAsFixed(2)}',
                  color: AppColors.laborAccent,
                  icon: Icons.engineering,
                ),
              ),
            ],
          ),
        ],
      );
    }

    // Fallback si no hay presupuesto
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: _SummaryCard(
            label: 'TOTAL',
            value: '$currencySymbol ${totalExpenses.toStringAsFixed(2)}',
            color: primaryColor,
            isMain: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: [
              _SummaryCard(
                label: 'MATERIALES',
                value: '$currencySymbol ${materialTotal.toStringAsFixed(2)}',
                color: AppColors.materialAccent,
                icon: Icons.view_in_ar,
              ),
              const SizedBox(height: 12),
              _SummaryCard(
                label: 'MANO DE OBRA',
                value: '$currencySymbol ${laborTotal.toStringAsFixed(2)}',
                color: AppColors.laborAccent,
                icon: Icons.engineering,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData? icon;
  final bool isMain;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
    this.icon,
    this.isMain = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(isMain ? 20 : 14),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isMain ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontSize: 10,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          SizedBox(height: isMain ? 12 : 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: AppColors.onSurface,
                fontSize: isMain ? 28 : 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
