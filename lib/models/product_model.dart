class ProductModel {
  final int? id;
  final String name;
  final String barcode;
  final double quantity;
  final String unitName; // كيلو، قطعة، كرتونة
  final double basePrice; // السعر الأساسي للوحدة
  final String baseCurrency; // دولار، ل.س جديدة، ل.س قديمة
  final double purchaseExchangeRate; // سعر الصرف وقت إضافة المنتج
  final double protectedLiraPrice; // السعر المحمي بالليرة الجديدة (عشان ما نخسر)

  ProductModel({
    this.id,
    required this.name,
    this.barcode = '',
    required this.quantity,
    required this.unitName,
    required this.basePrice,
    required this.baseCurrency,
    required this.purchaseExchangeRate,
    required this.protectedLiraPrice,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'barcode': barcode,
      'quantity': quantity,
      'unit_name': unitName,
      'base_price': basePrice,
      'base_currency': baseCurrency,
      'purchase_exchange_rate': purchaseExchangeRate,
      'protected_lira_price': protectedLiraPrice,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'],
      name: map['name'],
      barcode: map['barcode'] ?? '',
      quantity: map['quantity'],
      unitName: map['unit_name'],
      basePrice: map['base_price'],
      baseCurrency: map['base_currency'],
      purchaseExchangeRate: map['purchase_exchange_rate'],
      protectedLiraPrice: map['protected_lira_price'],
    );
  }
}
