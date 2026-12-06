// دوال مساعدة للاستيراد
Future<void> insertCategoryWithId(Map<String, dynamic> map) async {
  final db = await database;
  await db.insert('categories', map, conflictAlgorithm: ConflictAlgorithm.replace);
}

Future<void> insertTransactionWithId(Map<String, dynamic> map) async {
  final db = await database;
  await db.insert('transactions', map, conflictAlgorithm: ConflictAlgorithm.replace);
}

Future<void> insertDebtWithId(Map<String, dynamic> map) async {
  final db = await database;
  await db.insert('debts', map, conflictAlgorithm: ConflictAlgorithm.replace);
}
