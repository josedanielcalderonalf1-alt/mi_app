import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../theme/app_colors.dart';
import '../../../core/providers/expenses_provider.dart';
import '../../../core/providers/onboarding_provider.dart';
import '../widgets/expense_tile.dart';

class HistoryScreen extends ConsumerWidget {
  final String projectId;
  const HistoryScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final allExpenses = ref.watch(expensesProvider);
    final currency = ref.watch(onboardingProvider).currencySymbol;
    final projectExpenses = allExpenses
        .where((e) => e.projectId == projectId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Historial'),
      ),
      body: projectExpenses.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 64, color: AppColors.surfaceContainerHighest),
                  const SizedBox(height: 16),
                  Text('Sin registros aún',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('Registra gastos para verlos aquí.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.outline,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: projectExpenses.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ExpenseTile(
                    expense: projectExpenses[index],
                    currencySymbol: currency,
                    onDelete: () {
                      ref.read(expensesProvider.notifier)
                          .removeExpense(projectExpenses[index].id);
                    },
                  ),
                );
              },
            ),
    );
  }
}
