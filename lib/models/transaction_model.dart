class TransactionModel {
  final int? id;
  final int categoryId;
  final String type; // 'deposit' أو 'withdraw'
  final double amount; // المبلغ الإجمالي للعملية
  final double paidAmount; // المبلغ المدفوع فعلياً (نقداً)
  final double quantity;
  final String currency;
  final DateTime date;
  final String note;
  final String priority; 
  final String personName; // اسم الشخص (للدين أو الآجل)
  final String paymentStatus; // 'نقدي'، 'آجل'، 'جزئي'

  TransactionModel({
    this.id,
    required this.categoryId,
    required this.type,
    required this.amount,
    this.paidAmount = 0.0, // افتراضياً صفر
    this.quantity = 0.0,
    required this.currency,
    required this.date,
    this.note = '',
    this.priority = 'عادية',
    this.personName = '',
    this.paymentStatus = 'نقدي',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'type': type,
      'amount': amount,
      'paid_amount': paidAmount,
      'quantity': quantity,
      'currency': currency,
      'date': date.toIso8601String(),
      'note': note,
      'priority': priority,
      'person_name': personName,
      'payment_status': paymentStatus,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      categoryId: map['category_id'],
      type: map['type'],
      amount: map['amount'],
      paidAmount: map['paid_amount'] ?? map['amount'], // للتوافق مع القديم
      quantity: map['quantity'] ?? 0.0,
      currency: map['currency'],
      date: DateTime.parse(map['date']),
      note: map['note'] ?? '',
      priority: map['priority'] ?? 'عادية',
      personName: map['person_name'] ?? '',
      paymentStatus: map['payment_status'] ?? 'نقدي',
    );
  }
}
