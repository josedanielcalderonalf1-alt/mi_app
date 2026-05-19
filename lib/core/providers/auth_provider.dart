import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthNotifier extends Notifier<bool> {
  StreamSubscription<AuthState>? _subscription;

  @override
  bool build() {
    _subscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final session = data.session;
      state = session != null;
    });

    ref.onDispose(() {
      _subscription?.cancel();
    });

    return Supabase.instance.client.auth.currentSession != null;
  }

  Future<bool> login(String email, String password) async {
    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      state = response.session != null;
      return true;
    } on AuthException catch (e) {
      // Si el usuario no existe, intentamos registrarlo automáticamente para facilitar las pruebas
      if (e.message.contains('Invalid login credentials') || 
          e.message.contains('not found') ||
          e.message.contains('invalid')) {
        try {
          final signUpResponse = await Supabase.instance.client.auth.signUp(
            email: email,
            password: password,
          );
          state = signUpResponse.session != null;
          return true;
        } catch (signUpError) {
          debugPrint('Error en signUp automático: $signUpError');
          return false;
        }
      }
      debugPrint('Error en login: $e');
      return false;
    } catch (e) {
      debugPrint('Error general en login: $e');
      return false;
    }
  }

  Future<void> logout() async {
    await Supabase.instance.client.auth.signOut();
    state = false;
  }
}

final authProvider = NotifierProvider<AuthNotifier, bool>(() {
  return AuthNotifier();
});
