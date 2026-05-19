import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/project_card.dart';
import '../../../core/providers/projects_provider.dart';
import '../../../core/providers/quotes_provider.dart';
import '../../../core/providers/onboarding_provider.dart';
import '../../../theme/app_colors.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider);
    final quotes = ref.watch(quotesProvider);
    final currency = ref.watch(onboardingProvider).currencySymbol;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Gestión de Obras'),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {},
            ),
            const SizedBox(width: 8),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.apartment_outlined), text: 'Obras Activas'),
              Tab(icon: Icon(Icons.request_quote_outlined), text: 'Cotizaciones'),
            ],
            indicatorColor: AppColors.primaryContainer,
            labelColor: AppColors.primaryContainer,
            unselectedLabelColor: AppColors.outline,
          ),
        ),
        body: TabBarView(
          children: [
            // Pestaña 1: Obras Activas
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Expanded(
                    child: projects.isEmpty
                        ? Center(
                            child: Text(
                              'Aún no tienes obras.\nCrea una para empezar.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: projects.length,
                            itemBuilder: (context, index) {
                              final project = projects[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16.0),
                                child: ProjectCard(
                                  title: project.name,
                                  status: project.status,
                                  budget: project.budget,
                                  clientName: project.clientName,
                                  currencySymbol: currency,
                                  onTap: () => context.go('/home/workspace/${project.id}'),
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: () => _showCreateProjectBottomSheet(context, ref),
                      icon: const Icon(Icons.add_business_rounded, size: 22),
                      label: const Text('+ CREAR NUEVA OBRA', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryContainer,
                        foregroundColor: AppColors.onPrimaryContainer,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Pestaña 2: Cotizaciones Emitidas
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Expanded(
                    child: quotes.isEmpty
                        ? Center(
                            child: Text(
                              'Aún no tienes cotizaciones emitidas.\nCrea una antes de iniciar tu obra.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: quotes.length,
                            itemBuilder: (context, index) {
                              final quote = quotes[index];
                              final theme = Theme.of(context);
                              final isPending = quote.status == 'Pendiente';

                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceContainerLowest,
                                  border: Border.all(color: AppColors.surfaceContainerHighest),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(quote.quoteNumber,
                                          style: theme.textTheme.labelMedium?.copyWith(
                                            color: AppColors.primaryContainer, fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: isPending
                                                ? const Color(0xFFF59E0B).withValues(alpha: 0.15)
                                                : const Color(0xFF10B981).withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(quote.status,
                                            style: theme.textTheme.labelSmall?.copyWith(
                                              color: isPending ? const Color(0xFFD97706) : const Color(0xFF059669),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(quote.projectName,
                                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 4),
                                    Text('Cliente: ${quote.clientName}',
                                      style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant),
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('Total Cotizado:', style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.outline)),
                                        Text('$currency ${quote.total.toStringAsFixed(2)}',
                                          style: theme.textTheme.titleLarge?.copyWith(
                                            color: AppColors.primaryContainer, fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (isPending) ...[
                                      const SizedBox(height: 20),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 48,
                                        child: ElevatedButton.icon(
                                          onPressed: () {
                                            _showCreateProjectBottomSheet(
                                              context,
                                              ref,
                                              initialName: quote.projectName,
                                              initialBudget: quote.total,
                                              initialClient: quote.clientName,
                                              initialAddress: quote.clientAddress,
                                              quoteId: quote.id,
                                            );
                                          },
                                          icon: const Icon(Icons.check_circle_outline, size: 20),
                                          label: const Text('Aprobar y Crear Obra', style: TextStyle(fontWeight: FontWeight.w600)),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFF10B981),
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            elevation: 0,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: () => context.go('/home/create-quote'),
                      icon: const Icon(Icons.post_add_rounded, size: 22),
                      label: const Text('+ NUEVA COTIZACIÓN', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryContainer,
                        foregroundColor: AppColors.onPrimaryContainer,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateProjectBottomSheet(
    BuildContext context,
    WidgetRef ref, {
    String? initialName,
    double? initialBudget,
    String? initialClient,
    String? initialAddress,
    String? quoteId,
  }) {
    final nameCtrl = TextEditingController(text: initialName);
    final budgetCtrl = TextEditingController(text: initialBudget?.toStringAsFixed(2));
    final clientCtrl = TextEditingController(text: initialClient);
    final addressCtrl = TextEditingController(text: initialAddress);
    DateTime? selectedDate = DateTime.now();

    final theme = Theme.of(context);
    final currency = ref.read(onboardingProvider).currencySymbol;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateModal) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.surfaceContainerHighest,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 48, height: 5,
                          decoration: BoxDecoration(
                            color: AppColors.onSurfaceVariant.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text('Crear Nueva Obra',
                        style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text('Ingresa los datos iniciales para configurar el presupuesto base y controlar tus márgenes.',
                        style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 24),
                      _StyledTextField(controller: nameCtrl, label: 'Nombre del Proyecto *', hint: 'Ej. Edificio Las Camelias', icon: Icons.apartment_outlined),
                      const SizedBox(height: 16),
                      _StyledTextField(controller: budgetCtrl, label: 'Presupuesto Base ($currency) *', hint: 'Monto cobrado al cliente', icon: Icons.monetization_on_outlined, keyboardType: TextInputType.number),
                      const SizedBox(height: 16),
                      _StyledTextField(controller: clientCtrl, label: 'Nombre del Cliente', hint: 'Ej. Inmobiliaria XYZ', icon: Icons.person_outline),
                      const SizedBox(height: 16),
                      _StyledTextField(controller: addressCtrl, label: 'Dirección de la Obra', hint: 'Ej. Av. Principal 456', icon: Icons.location_on_outlined),
                      const SizedBox(height: 16),
                      // Selector de Fecha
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
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLowest,
                            border: Border.all(color: AppColors.surfaceContainerHighest.withValues(alpha: 0.5)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_outlined, size: 20, color: AppColors.outline),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Fecha de Inicio Estimada', style: theme.textTheme.labelSmall?.copyWith(color: AppColors.outline)),
                                    const SizedBox(height: 2),
                                    Text(
                                      selectedDate != null ? '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}' : 'Seleccionar fecha',
                                      style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.onSurface),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            final name = nameCtrl.text.trim();
                            final budget = double.tryParse(budgetCtrl.text) ?? 0.0;
                            final client = clientCtrl.text.trim();
                            final address = addressCtrl.text.trim();

                            if (name.isEmpty) {
                              ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('El nombre del proyecto es obligatorio')));
                              return;
                            }

                            ref.read(projectsProvider.notifier).addProject(
                              name,
                              budget: budget,
                              clientName: client.isNotEmpty ? client : null,
                              address: address.isNotEmpty ? address : null,
                              startDate: selectedDate,
                            );

                            if (quoteId != null) {
                              ref.read(quotesProvider.notifier).updateQuoteStatus(quoteId, 'Aprobada');
                            }

                            Navigator.pop(ctx);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryContainer,
                            foregroundColor: AppColors.onPrimaryContainer,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          child: const Text('CREAR PROYECTO', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _StyledTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final TextInputType? keyboardType;

  const _StyledTextField({
    required this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.onSurface),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon, size: 20) : null,
        labelStyle: const TextStyle(color: AppColors.outline),
        hintStyle: TextStyle(color: AppColors.outline.withValues(alpha: 0.5)),
        filled: true,
        fillColor: AppColors.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.surfaceContainerHighest.withValues(alpha: 0.5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.surfaceContainerHighest.withValues(alpha: 0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryContainer),
        ),
      ),
    );
  }
}
