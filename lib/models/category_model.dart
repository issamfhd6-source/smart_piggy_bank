class CategoryModel {
  final int? id;
  final String name;
  final String currency;
  final String profitType; 
  final String unitName; 
  final double profitValue; 
  final double amountBase; 
  final double totalProfit;

  CategoryModel({
    this.id,
    required this.name,
    required this.currency,
    required this.profitType,
    this.unitName = '',
    required this.profitValue,
    this.amountBase = 1000,
    this.totalProfit = 0.0,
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
      'total_profit': totalProfit,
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
      amountBase: map['amount_base'] ?? 1000,
      totalProfit: map['total_profit'] ?? 0.0,
    );
  }
}
