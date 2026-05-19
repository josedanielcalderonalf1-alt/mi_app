import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../theme/app_colors.dart';

class OnboardingState {
  final bool hasCompletedOnboarding;
  final String companyName;
  final Color corporateColor;
  final String currencySymbol; // S/ o $
  final String companySlogan;
  final String companyRuc;
  final String companyAddress;
  final String companyLogoPath;

  OnboardingState({
    this.hasCompletedOnboarding = false,
    this.companyName = '',
    this.corporateColor = AppColors.primaryContainer,
    this.currencySymbol = 'S/',
    this.companySlogan = '',
    this.companyRuc = '',
    this.companyAddress = '',
    this.companyLogoPath = '',
  });

  OnboardingState copyWith({
    bool? hasCompletedOnboarding,
    String? companyName,
    Color? corporateColor,
    String? currencySymbol,
    String? companySlogan,
    String? companyRuc,
    String? companyAddress,
    String? companyLogoPath,
  }) {
    return OnboardingState(
      hasCompletedOnboarding: hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      companyName: companyName ?? this.companyName,
      corporateColor: corporateColor ?? this.corporateColor,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      companySlogan: companySlogan ?? this.companySlogan,
      companyRuc: companyRuc ?? this.companyRuc,
      companyAddress: companyAddress ?? this.companyAddress,
      companyLogoPath: companyLogoPath ?? this.companyLogoPath,
    );
  }
}

class OnboardingNotifier extends Notifier<OnboardingState> {
  StreamSubscription<AuthState>? _authSubscription;

  @override
  OnboardingState build() {
    // Escuchar cambios en la sesión de Supabase
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.session != null) {
        _fetchOnboardingData();
      } else {
        // Reset state si cierra sesión
        state = OnboardingState();
      }
    });

    ref.onDispose(() {
      _authSubscription?.cancel();
    });

    // Iniciar carga si ya hay un usuario logueado al arrancar
    if (Supabase.instance.client.auth.currentSession != null) {
      _fetchOnboardingData();
    }

    return OnboardingState();
  }

  Future<void> _fetchOnboardingData() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    try {
      final response = await Supabase.instance.client
          .from('onboarding')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      if (response != null) {
        Color parsedColor = AppColors.primaryContainer;
        try {
          final colorString = response['corporate_color'] as String;
          parsedColor = Color(int.parse(colorString));
        } catch (_) {}

        state = OnboardingState(
          hasCompletedOnboarding: true,
          companyName: response['company_name'] ?? '',
          corporateColor: parsedColor,
          currencySymbol: response['currency_symbol'] ?? 'S/',
          companySlogan: response['company_slogan'] ?? '',
          companyRuc: response['company_ruc'] ?? '',
          companyAddress: response['company_address'] ?? '',
          companyLogoPath: response['company_logo_path'] ?? '',
        );
      }
    } catch (e) {
      debugPrint('Error fetching onboarding: $e');
    }
  }

  Future<void> updateBusinessProfile({
    String? name,
    Color? color,
    String? currency,
    String? slogan,
    String? ruc,
    String? address,
    String? logoPath,
  }) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    final newState = state.copyWith(
      hasCompletedOnboarding: true,
      companyName: name,
      corporateColor: color,
      currencySymbol: currency,
      companySlogan: slogan,
      companyRuc: ruc,
      companyAddress: address,
      companyLogoPath: logoPath,
    );
    state = newState;

    try {
      await Supabase.instance.client.from('onboarding').upsert({
        'user_id': user.id,
        'company_name': newState.companyName,
        'corporate_color': newState.corporateColor.toARGB32().toString(),
        'currency_symbol': newState.currencySymbol,
        'company_slogan': newState.companySlogan,
        'company_ruc': newState.companyRuc,
        'company_address': newState.companyAddress,
        'company_logo_path': newState.companyLogoPath,
      });
    } catch (e) {
      debugPrint('Error saving business profile: $e');
    }
  }

  Future<void> completeOnboarding(String name, Color color, String currency) async {
    return updateBusinessProfile(name: name, color: color, currency: currency);
  }

  void loadState(OnboardingState savedState) {
    state = savedState;
  }
}

final onboardingProvider = NotifierProvider<OnboardingNotifier, OnboardingState>(() {
  return OnboardingNotifier();
});
