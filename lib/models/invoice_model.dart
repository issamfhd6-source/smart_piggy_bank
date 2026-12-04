class InvoiceModel {
  final int? id;
  final DateTime date;
  final double exchangeRateAtSale;
  final double totalNewLira;
  final double totalOldLira;
  final double totalUsd;
  final String customerName;

  InvoiceModel({
    this.id,
    required this.date,
    required this.exchangeRateAtSale,
    required this.totalNewLira,
    required this.totalOldLira,
    required this.totalUsd,
    this.customerName = 'زبون نقدي',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'exchange_rate': exchangeRateAtSale,
      'total_new_lira': totalNewLira,
      'total_old_lira': totalOldLira,
      'total_usd': totalUsd,
      'customer_name': customerName,
    };
  }

  factory InvoiceModel.fromMap(Map<String, dynamic> map) {
    return InvoiceModel(
      id: map['id'],
      date: DateTime.parse(map['date']),
      exchangeRateAtSale: map['exchange_rate'],
      totalNewLira: map['total_new_lira'],
      totalOldLira: map['total_old_lira'],
      totalUsd: map['total_usd'],
      customerName: map['customer_name'] ?? 'زبون نقدي',
    );
  }
}
