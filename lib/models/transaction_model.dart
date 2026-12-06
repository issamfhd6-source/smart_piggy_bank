class TransactionModel {
  final int? id;
  final String title;
  final double amount;
  final DateTime date;
  final String type; // مثلاً: 'income' أو 'expense'

  TransactionModel({
    this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
  });

  // ... بقية الدوال مثل toMap و fromMap
}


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
