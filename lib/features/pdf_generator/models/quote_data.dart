class QuoteItem {
  final String description;
  final double quantity;
  final double unitPrice;
  final String unit; // ej. m2, ml, pza, glo

  QuoteItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    this.unit = 'und',
  });

  double get total => quantity * unitPrice;
}

class QuoteData {
  final String quoteNumber;
  final DateTime date;
  final DateTime validUntil;
  final String contractorName;
  final String contractorPhone;
  final String contractorEmail;
  final String clientName;
  final String projectName;
  final String projectAddress;
  final List<QuoteItem> items;
  final String paymentTerms; // ej. 50% anticipo, 50% contra entrega
  final String notes;
  final String currencySymbol;

  QuoteData({
    required this.quoteNumber,
    required this.date,
    required this.validUntil,
    required this.contractorName,
    required this.contractorPhone,
    required this.contractorEmail,
    required this.clientName,
    required this.projectName,
    required this.projectAddress,
    required this.items,
    required this.paymentTerms,
    required this.notes,
    this.currencySymbol = '\$',
  });

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.total);
  double get total => subtotal; // Aquí se podría agregar impuestos si aplica en el futuro
}
