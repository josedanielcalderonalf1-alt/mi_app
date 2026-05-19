import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class Project {
  final String id;
  final String name;
  final String status;
  final double budget;
  final String? clientName;
  final String? address;
  final DateTime? startDate;

  Project({
    required this.id,
    required this.name,
    required this.status,
    this.budget = 0.0,
    this.clientName,
    this.address,
    this.startDate,
  });
}

class ProjectsNotifier extends Notifier<List<Project>> {
  StreamSubscription<AuthState>? _authSubscription;

  @override
  List<Project> build() {
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.session != null) {
        _fetchProjects();
      } else {
        state = [];
      }
    });

    ref.onDispose(() {
      _authSubscription?.cancel();
    });

    if (Supabase.instance.client.auth.currentSession != null) {
      _fetchProjects();
    }

    return [];
  }

  Future<void> _fetchProjects() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    try {
      final response = await Supabase.instance.client
          .from('projects')
          .select()
          .eq('user_id', user.id)
          .order('created_at');

      final projects = (response as List<dynamic>).map((row) {
        return Project(
          id: row['id'],
          name: row['name'],
          status: row['status'],
          budget: (row['budget'] as num?)?.toDouble() ?? 0.0,
          clientName: row['client_name'],
          address: row['address'],
          startDate: row['start_date'] != null ? DateTime.tryParse(row['start_date']) : null,
        );
      }).toList();

      state = projects;
    } catch (e) {
      debugPrint('Error fetching projects: $e');
    }
  }

  Future<void> addProject(
    String name, {
    double budget = 0.0,
    String? clientName,
    String? address,
    DateTime? startDate,
  }) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    final tempId = const Uuid().v4();
    final newProject = Project(
      id: tempId,
      name: name,
      status: 'Planificación',
      budget: budget,
      clientName: clientName,
      address: address,
      startDate: startDate,
    );

    // Optimistic UI update para una experiencia instantánea y fluida
    state = [...state, newProject];

    try {
      final response = await Supabase.instance.client
          .from('projects')
          .insert({
            'user_id': user.id,
            'name': name,
            'status': 'Planificación',
            'budget': budget,
            'client_name': clientName,
            'address': address,
            'start_date': startDate?.toIso8601String(),
          })
          .select()
          .single();

      final realProject = Project(
        id: response['id'],
        name: response['name'],
        status: response['status'],
        budget: (response['budget'] as num?)?.toDouble() ?? 0.0,
        clientName: response['client_name'],
        address: response['address'],
        startDate: response['start_date'] != null ? DateTime.tryParse(response['start_date']) : null,
      );

      state = state.map((p) => p.id == tempId ? realProject : p).toList();
    } catch (e) {
      debugPrint('Error adding project: $e');
      // Revertir en caso de error
      state = state.where((p) => p.id != tempId).toList();
    }
  }

  Project? getProjectById(String id) {
    try {
      return state.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }
}

final projectsProvider = NotifierProvider<ProjectsNotifier, List<Project>>(() {
  return ProjectsNotifier();
});
