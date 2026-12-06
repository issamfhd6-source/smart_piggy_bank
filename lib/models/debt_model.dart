class DebtModel {
  final int? id;
  final String personName;
  final double amount;
  final double paidAmount;
  final String type; // 'لي' (عندي سلفة) أو 'عليي' (أنا مدين)
  final int categoryId; // -2 يعني إيراد مباشر (بدون توفير)
  final DateTime date;
  final String notes;

  DebtModel({
    this.id,
    required this.personName,
    required this.amount,
    this.paidAmount = 0,
    required this.type,
    this.categoryId = -2,
    required this.date,
    this.notes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'person_name': personName,
      'amount': amount,
      'paid_amount': paidAmount,
      'type': type,
      'category_id': categoryId,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  factory DebtModel.fromMap(Map<String, dynamic> map) {
    return DebtModel(
      id: map['id'],
      personName: map['person_name'],
      amount: map['amount'],
      paidAmount: map['paid_amount'] ?? 0,
      type: map['type'],
      categoryId: map['category_id'] ?? -2,
      date: DateTime.parse(map['date']),
      notes: map['notes'] ?? '',
    );
  }
}
