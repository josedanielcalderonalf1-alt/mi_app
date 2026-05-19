import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../theme/app_colors.dart';
import '../../../core/providers/onboarding_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _companyNameController = TextEditingController();
  int _selectedColorIndex = 0;
  int _selectedCurrencyIndex = 0;

  // Paleta de colores premium para elegir
  final List<Color> _colors = [
    const Color(0xFF0B6EC2), // Azul corporativo
    const Color(0xFF1B9E4B), // Verde construcción
    const Color(0xFFD4A017), // Dorado premium
    const Color(0xFFCC3333), // Rojo ingeniería
    const Color(0xFF7C3AED), // Violeta moderno
    const Color(0xFF0891B2), // Cian tech
  ];

  final List<String> _colorNames = [
    'Azul', 'Verde', 'Dorado', 'Rojo', 'Violeta', 'Cian',
  ];

  final List<Map<String, String>> _currencies = [
    {'symbol': 'S/', 'name': 'Soles (PEN)'},
    {'symbol': '\$', 'name': 'Dólares (USD)'},
  ];

  @override
  void dispose() {
    _companyNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 48.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Bienvenido a ObrasCheck.\nVamos a configurar tu empresa.',
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 48),

              // Form Section
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ─── Nombre Comercial ───
                      Text(
                        'NOMBRE COMERCIAL',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.outline,
                          letterSpacing: 2.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _companyNameController,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppColors.onSurface,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Ej. Constructora Andina',
                          hintStyle: theme.textTheme.bodyLarge?.copyWith(
                            color: AppColors.onSurfaceVariant.withValues(alpha: 0.5),
                          ),
                          filled: false,
                          contentPadding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 0),
                          border: const UnderlineInputBorder(
                            borderSide: BorderSide(color: AppColors.surfaceContainerHighest),
                          ),
                          enabledBorder: const UnderlineInputBorder(
                            borderSide: BorderSide(color: AppColors.surfaceContainerHighest),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: _colors[_selectedColorIndex]),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),

                      // ─── Color Corporativo ───
                      Text(
                        'COLOR CORPORATIVO',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.outline,
                          letterSpacing: 2.0,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: List.generate(_colors.length, (index) {
                          return _buildColorOption(index, _colors[index]);
                        }),
                      ),
                      const SizedBox(height: 8),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Text(
                          _colorNames[_selectedColorIndex],
                          key: ValueKey(_selectedColorIndex),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: _colors[_selectedColorIndex],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),

                      // ─── Moneda ───
                      Text(
                        'MONEDA',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.outline,
                          letterSpacing: 2.0,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: List.generate(_currencies.length, (index) {
                          final isSelected = _selectedCurrencyIndex == index;
                          return Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedCurrencyIndex = index),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? _colors[_selectedColorIndex].withValues(alpha: 0.15)
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: isSelected
                                        ? _colors[_selectedColorIndex]
                                        : AppColors.surfaceContainerHighest,
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      _currencies[index]['symbol']!,
                                      style: theme.textTheme.headlineMedium?.copyWith(
                                        color: isSelected
                                            ? _colors[_selectedColorIndex]
                                            : AppColors.onSurfaceVariant,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _currencies[index]['name']!,
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: isSelected
                                            ? AppColors.onSurface
                                            : AppColors.outline,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Podrás cambiar esto más adelante.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.outline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Footer Action
              SizedBox(
                width: double.infinity,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _colors[_selectedColorIndex],
                    ),
                    onPressed: () {
                      final name = _companyNameController.text.trim();
                      final color = _colors[_selectedColorIndex];
                      final currency = _currencies[_selectedCurrencyIndex]['symbol']!;

                      ref.read(onboardingProvider.notifier).completeOnboarding(
                        name.isEmpty ? 'Mi Constructora' : name,
                        color,
                        currency,
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text(
                          'COMENZAR',
                          style: TextStyle(letterSpacing: 1.2),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildColorOption(int index, Color color) {
    final isSelected = _selectedColorIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedColorIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(
            color: isSelected ? Colors.white : Colors.transparent,
            width: 2.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.6),
                    spreadRadius: 2,
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        child: isSelected
            ? const Icon(Icons.check, color: Colors.white, size: 20)
            : null,
      ),
    );
  }
}
