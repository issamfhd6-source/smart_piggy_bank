class CategoryModel {
  final int? id;
  final String name;
  final String currency;
  final String profitType; // 'unit' أو 'amount' أو 'percentage'
  final String unitName; 
  final double profitValue; 
  final double amountBase; 
  final double savingsPercentage; // نسبة التوفير (مثلاً 20)

  CategoryModel({
    this.id,
    required this.name,
    required this.currency,
    required this.profitType,
    this.unitName = '',
    required this.profitValue,
    this.amountBase = 10,
    this.savingsPercentage = 20.0, // افتراضي 20%
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'currency': currency,
      'profit_type': profitType,
      'unit_name': unitName,
      'profit_value': profitValue,
      'amount_base': amountBase,
      'savings_percentage': savingsPercentage,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'],
      name: map['name'],
      currency: map['currency'],
      profitType: map['profit_type'],
      unitName: map['unit_name'] ?? '',
      profitValue: map['profit_value'],
      amountBase: map['amount_base'] ?? 10,
      savingsPercentage: map['savings_percentage'] ?? 20.0,
    );
  }
}
