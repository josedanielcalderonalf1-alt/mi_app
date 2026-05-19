enum ExpenseType { material, labor }

class Expense {
  final String id;
  final String projectId;
  final ExpenseType type;
  final String description;
  final double quantity;
  final double unitPrice;
  final double total;
  final String? provider;      // Solo para materiales
  final String? workerName;    // Solo para mano de obra
  final String? role;          // Solo para mano de obra
  final double? hours;         // Solo para mano de obra
  final double? hourlyRate;    // Solo para mano de obra
  final String? receiptPath;   // Ruta o URL de la foto de la factura/boleta
  final DateTime createdAt;

  Expense({
    required this.id,
    required this.projectId,
    required this.type,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.createdAt,
    this.provider,
    this.workerName,
    this.role,
    this.hours,
    this.hourlyRate,
    this.receiptPath,
  }) : total = quantity * unitPrice;

  // Para serializar a JSON (persistencia)
  Map<String, dynamic> toJson() => {
    'id': id,
    'projectId': projectId,
    'type': type.name,
    'description': description,
    'quantity': quantity,
    'unitPrice': unitPrice,
    'total': total,
    'provider': provider,
    'workerName': workerName,
    'role': role,
    'hours': hours,
    'hourlyRate': hourlyRate,
    'receiptPath': receiptPath,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
    id: json['id'],
    projectId: json['projectId'],
    type: ExpenseType.values.byName(json['type']),
    description: json['description'],
    quantity: (json['quantity'] as num).toDouble(),
    unitPrice: (json['unitPrice'] as num).toDouble(),
    createdAt: DateTime.parse(json['createdAt']),
    provider: json['provider'],
    workerName: json['workerName'],
    role: json['role'],
    hours: (json['hours'] as num?)?.toDouble(),
    hourlyRate: (json['hourlyRate'] as num?)?.toDouble(),
    receiptPath: json['receiptPath'],
  );
}
