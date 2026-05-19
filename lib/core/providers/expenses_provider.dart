import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/expense.dart';

class ExpensesNotifier extends Notifier<List<Expense>> {
  StreamSubscription<AuthState>? _authSubscription;

  @override
  List<Expense> build() {
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.session != null) {
        _fetchExpenses();
      } else {
        state = [];
      }
    });

    ref.onDispose(() {
      _authSubscription?.cancel();
    });

    if (Supabase.instance.client.auth.currentSession != null) {
      _fetchExpenses();
    }

    return [];
  }

  Future<void> _fetchExpenses() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    try {
      final response = await Supabase.instance.client
          .from('expenses')
          .select()
          .eq('user_id', user.id)
          .order('created_at');

      final expenses = (response as List<dynamic>).map((row) {
        return Expense(
          id: row['id'],
          projectId: row['project_id'],
          type: ExpenseType.values.byName(row['type']),
          description: row['description'],
          quantity: (row['quantity'] as num).toDouble(),
          unitPrice: (row['unit_price'] as num).toDouble(),
          createdAt: DateTime.parse(row['created_at']),
          provider: row['provider'],
          workerName: row['worker_name'],
          role: row['role'],
          hours: (row['hours'] as num?)?.toDouble(),
          hourlyRate: (row['hourly_rate'] as num?)?.toDouble(),
          receiptPath: row['receipt_path'],
        );
      }).toList();

      state = expenses;
    } catch (e) {
      debugPrint('Error fetching expenses: $e');
    }
  }

  Future<void> addExpense(Expense expense) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    // Optimistic UI update para respuesta inmediata en la interfaz
    state = [...state, expense];

    try {
      await Supabase.instance.client.from('expenses').insert({
        'id': expense.id,
        'user_id': user.id,
        'project_id': expense.projectId,
        'type': expense.type.name,
        'description': expense.description,
        'quantity': expense.quantity,
        'unit_price': expense.unitPrice,
        'total': expense.total,
        'provider': expense.provider,
        'worker_name': expense.workerName,
        'role': expense.role,
        'hours': expense.hours,
        'hourly_rate': expense.hourlyRate,
        'receipt_path': expense.receiptPath,
        'created_at': expense.createdAt.toIso8601String(),
      });
    } catch (e) {
      debugPrint('Error adding expense: $e');
      // Revertir en caso de error
      state = state.where((item) => item.id != expense.id).toList();
    }
  }

  Future<void> removeExpense(String id) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    try {
      final removedExpense = state.firstWhere((e) => e.id == id);
      // Optimistic UI update
      state = state.where((e) => e.id != id).toList();

      try {
        await Supabase.instance.client
            .from('expenses')
            .delete()
            .eq('id', id)
            .eq('user_id', user.id);
      } catch (e) {
        debugPrint('Error removing expense: $e');
        // Revertir si falla
        state = [...state, removedExpense];
      }
    } catch (_) {}
  }

  List<Expense> getByProject(String projectId) {
    return state.where((e) => e.projectId == projectId).toList();
  }

  List<Expense> getMaterialsByProject(String projectId) {
    return state
        .where((e) => e.projectId == projectId && e.type == ExpenseType.material)
        .toList();
  }

  List<Expense> getLaborByProject(String projectId) {
    return state
        .where((e) => e.projectId == projectId && e.type == ExpenseType.labor)
        .toList();
  }

  double getTotalByProject(String projectId) {
    return getByProject(projectId).fold(0.0, (sum, e) => sum + e.total);
  }

  double getMaterialTotalByProject(String projectId) {
    return getMaterialsByProject(projectId).fold(0.0, (sum, e) => sum + e.total);
  }

  double getLaborTotalByProject(String projectId) {
    return getLaborByProject(projectId).fold(0.0, (sum, e) => sum + e.total);
  }

  void loadExpenses(List<Expense> expenses) {
    state = expenses;
  }
}

final expensesProvider = NotifierProvider<ExpensesNotifier, List<Expense>>(() {
  return ExpensesNotifier();
});
