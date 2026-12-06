class TransactionModel {
  final int? id;
  final int categoryId; // -1 تعني صندوق التوفير
  final String type; // 'deposit' أو 'withdraw'
  final double amount;
  final String currency;
  final DateTime date;
  final String note;
  final String priority; 

  TransactionModel({
    this.id,
    required this.categoryId,
    required this.type,
    required this.amount,
    required this.currency,
    required this.date,
    this.note = '',
    this.priority = 'عادية',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'type': type,
      'amount': amount,
      'currency': currency,
      'date': date.toIso8601String(),
      'note': note,
      'priority': priority,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      categoryId: map['category_id'],
      type: map['type'],
      amount: map['amount'],
      currency: map['currency'],
      date: DateTime.parse(map['date']),
      note: map['note'] ?? '',
      priority: map['priority'] ?? 'عادية',
    );
  }
}
