class DebtPaymentModel {
  final int? id;
  final int debtId; // رقم الدين يلي بتتبع إلو هالدفعة
  final double amount;
  final DateTime date;

  DebtPaymentModel({
    this.id,
    required this.debtId,
    required this.amount,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'debt_id': debtId,
      'amount': amount,
      'date': date.toIso8601String(),
    };
  }

  factory DebtPaymentModel.fromMap(Map<String, dynamic> map) {
    return DebtPaymentModel(
      id: map['id'],
      debtId: map['debt_id'],
      amount: map['amount'],
      date: DateTime.parse(map['date']),
    );
  }
}
