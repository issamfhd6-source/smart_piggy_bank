class DebtModel {
  final int? id;
  final String personName;
  final double totalAmount; 
  final String type; // 'لي' أو 'عليي'
  final String currency;
  final int categoryId; // -2 يعني الحصالة العامة، أو رقم الصنف
  final DateTime date;
  final String notes;

  DebtModel({
    this.id,
    required this.personName,
    required this.totalAmount,
    required this.type,
    required this.currency,
    this.categoryId = -2, 
    required this.date,
    this.notes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'person_name': personName,
      'total_amount': totalAmount,
      'type': type,
      'currency': currency,
      'category_id': categoryId,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  factory DebtModel.fromMap(Map<String, dynamic> map) {
    return DebtModel(
      id: map['id'],
      personName: map['person_name'],
      totalAmount: map['total_amount'],
      type: map['type'],
      currency: map['currency'],
      categoryId: map['category_id'] ?? -2,
      date: DateTime.parse(map['date']),
      notes: map['notes'] ?? '',
    );
  }
}
