import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class Worker {
  final String id;
  final String name;
  final String role;
  final double hourlyRate;
  final DateTime createdAt;

  Worker({
    required this.id,
    required this.name,
    required this.role,
    required this.hourlyRate,
    required this.createdAt,
  });

  factory Worker.fromJson(Map<String, dynamic> json) {
    return Worker(
      id: json['id'] as String,
      name: json['name'] as String,
      role: json['role'] as String,
      hourlyRate: (json['hourly_rate'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson(String userId) {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'role': role,
      'hourly_rate': hourlyRate,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class WorkersNotifier extends Notifier<List<Worker>> {
  // ignore: unused_field
  StreamSubscription<AuthState>? _authSubscription;

  @override
  List<Worker> build() {
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.session != null) {
        fetchWorkers();
      } else {
        state = [];
      }
    });

    fetchWorkers();
    return [];
  }

  Future<void> fetchWorkers() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    try {
      final response = await Supabase.instance.client
          .from('workers')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      final workers = (response as List).map((json) => Worker.fromJson(json)).toList();
      state = workers;
    } catch (e) {
      debugPrint('Error fetching workers: $e');
    }
  }

  Future<void> addWorker(String name, String role, double hourlyRate) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    final newWorker = Worker(
      id: const Uuid().v4(),
      name: name,
      role: role,
      hourlyRate: hourlyRate,
      createdAt: DateTime.now(),
    );

    // Optimistic UI update
    state = [newWorker, ...state];

    try {
      await Supabase.instance.client.from('workers').insert(newWorker.toJson(user.id));
    } catch (e) {
      debugPrint('Error adding worker: $e');
      state = state.where((w) => w.id != newWorker.id).toList();
    }
  }

  Future<void> deleteWorker(String id) async {
    final previousState = [...state];
    state = state.where((w) => w.id != id).toList();

    try {
      await Supabase.instance.client.from('workers').delete().eq('id', id);
    } catch (e) {
      debugPrint('Error deleting worker: $e');
      state = previousState;
    }
  }
}

final workersProvider = NotifierProvider<WorkersNotifier, List<Worker>>(() {
  return WorkersNotifier();
});
