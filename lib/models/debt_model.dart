class DebtModel {
  final int? id;
  final String personName;
  final double totalAmount; // المبلغ الكلي للدين
  final String type; // 'لي' (بدو يعطيني) أو 'عليي' (أنا مدين)
  final String currency;
  final DateTime date;
  final String notes;

  DebtModel({
    this.id,
    required this.personName,
    required this.totalAmount,
    required this.type,
    required this.currency,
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
      date: DateTime.parse(map['date']),
      notes: map['notes'] ?? '',
    );
  }
}
