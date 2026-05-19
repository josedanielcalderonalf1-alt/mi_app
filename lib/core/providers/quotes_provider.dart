import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class QuoteItemModel {
  final String description;
  final double quantity;
  final double unitPrice;
  final String unit;

  QuoteItemModel({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.unit,
  });

  double get total => quantity * unitPrice;

  factory QuoteItemModel.fromJson(Map<String, dynamic> json) {
    return QuoteItemModel(
      description: json['description'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unitPrice: (json['unit_price'] as num).toDouble(),
      unit: json['unit'] as String? ?? 'und',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'quantity': quantity,
      'unit_price': unitPrice,
      'unit': unit,
    };
  }
}

class QuoteModel {
  final String id;
  final String? projectId;
  final String quoteNumber;
  final String projectName;
  final String clientName;
  final String? clientAddress;
  final List<QuoteItemModel> items;
  final double subtotal;
  final double igv;
  final double total;
  final String? paymentTerms;
  final String? notes;
  final String status; // 'Pendiente', 'Aprobada', 'Rechazada'
  final DateTime createdAt;

  QuoteModel({
    required this.id,
    this.projectId,
    required this.quoteNumber,
    required this.projectName,
    required this.clientName,
    this.clientAddress,
    required this.items,
    required this.subtotal,
    required this.igv,
    required this.total,
    this.paymentTerms,
    this.notes,
    required this.status,
    required this.createdAt,
  });

  factory QuoteModel.fromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List?) ?? [];
    return QuoteModel(
      id: json['id'] as String,
      projectId: json['project_id'] as String?,
      quoteNumber: json['quote_number'] as String,
      projectName: json['project_name'] as String,
      clientName: json['client_name'] as String,
      clientAddress: json['client_address'] as String?,
      items: itemsList.map((i) => QuoteItemModel.fromJson(i as Map<String, dynamic>)).toList(),
      subtotal: (json['subtotal'] as num).toDouble(),
      igv: (json['igv'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      paymentTerms: json['payment_terms'] as String?,
      notes: json['notes'] as String?,
      status: json['status'] as String? ?? 'Pendiente',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson(String userId) {
    return {
      'id': id,
      'user_id': userId,
      'project_id': projectId,
      'quote_number': quoteNumber,
      'project_name': projectName,
      'client_name': clientName,
      'client_address': clientAddress,
      'items': items.map((i) => i.toJson()).toList(),
      'subtotal': subtotal,
      'igv': igv,
      'total': total,
      'payment_terms': paymentTerms,
      'notes': notes,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  QuoteModel copyWith({
    String? id,
    String? projectId,
    String? quoteNumber,
    String? projectName,
    String? clientName,
    String? clientAddress,
    List<QuoteItemModel>? items,
    double? subtotal,
    double? igv,
    double? total,
    String? paymentTerms,
    String? notes,
    String? status,
    DateTime? createdAt,
  }) {
    return QuoteModel(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      quoteNumber: quoteNumber ?? this.quoteNumber,
      projectName: projectName ?? this.projectName,
      clientName: clientName ?? this.clientName,
      clientAddress: clientAddress ?? this.clientAddress,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      igv: igv ?? this.igv,
      total: total ?? this.total,
      paymentTerms: paymentTerms ?? this.paymentTerms,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class QuotesNotifier extends Notifier<List<QuoteModel>> {
  // ignore: unused_field
  StreamSubscription<AuthState>? _authSubscription;

  @override
  List<QuoteModel> build() {
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.session != null) {
        fetchQuotes();
      } else {
        state = [];
      }
    });

    fetchQuotes();
    return [];
  }

  Future<void> fetchQuotes() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    try {
      final response = await Supabase.instance.client
          .from('quotes')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      final quotes = (response as List).map((json) => QuoteModel.fromJson(json)).toList();
      state = quotes;
    } catch (e) {
      debugPrint('Error fetching quotes: $e');
    }
  }

  Future<void> addQuote(QuoteModel quote) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    // Optimistic UI update
    state = [quote, ...state];

    try {
      await Supabase.instance.client.from('quotes').insert(quote.toJson(user.id));
    } catch (e) {
      debugPrint('Error adding quote: $e');
      state = state.where((q) => q.id != quote.id).toList();
    }
  }

  Future<void> updateQuoteStatus(String quoteId, String newStatus, {String? projectId}) async {
    final previousState = [...state];
    state = state.map((q) {
      if (q.id == quoteId) {
        return q.copyWith(status: newStatus, projectId: projectId ?? q.projectId);
      }
      return q;
    }).toList();

    try {
      final updateData = <String, dynamic>{'status': newStatus};
      if (projectId != null) {
        updateData['project_id'] = projectId;
      }
      await Supabase.instance.client.from('quotes').update(updateData).eq('id', quoteId);
    } catch (e) {
      debugPrint('Error updating quote status: $e');
      state = previousState;
    }
  }

  Future<void> deleteQuote(String id) async {
    final previousState = [...state];
    state = state.where((q) => q.id != id).toList();

    try {
      await Supabase.instance.client.from('quotes').delete().eq('id', id);
    } catch (e) {
      debugPrint('Error deleting quote: $e');
      state = previousState;
    }
  }
}

final quotesProvider = NotifierProvider<QuotesNotifier, List<QuoteModel>>(() {
  return QuotesNotifier();
});
