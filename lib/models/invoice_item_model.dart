class InvoiceItemModel {
  final int? id;
  final int invoiceId;
  final int productId;
  final String productName;
  final double quantity;
  final double unitPrice; // السعر وقت البيع
  final String currency; // العملة وقت البيع
  final double totalPrice; // الكمية × السعر

  InvoiceItemModel({
    this.id,
    required this.invoiceId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.currency,
    required this.totalPrice,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'unit_price': unitPrice,
      'currency': currency,
      'total_price': totalPrice,
    };
  }

  factory InvoiceItemModel.fromMap(Map<String, dynamic> map) {
    return InvoiceItemModel(
      id: map['id'],
      invoiceId: map['invoice_id'],
      productId: map['product_id'],
      productName: map['product_name'],
      quantity: map['quantity'],
      unitPrice: map['unit_price'],
      currency: map['currency'],
      totalPrice: map['total_price'],
    );
  }
}
