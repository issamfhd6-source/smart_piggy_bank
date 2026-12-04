import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../data/database_helper.dart';

class CategoryProvider with ChangeNotifier {
  List<CategoryModel> _categories = [];
  List<TransactionModel> _transactions = [];
  double _exchangeRate = 152.0; // سعر الصرف الافتراضي
  
  List<CategoryModel> get categories => _categories;
  List<TransactionModel> get transactions => _transactions;
  double get exchangeRate => _exchangeRate;

  Future<void> loadData() async {
    _categories = await DatabaseHelper().getCategories();
    _transactions = await DatabaseHelper().getTransactions();
    // جلب سعر الصرف المحفوظ من الإعدادات
    final savedRate = await DatabaseHelper().getSetting('exchange_rate');
    if (savedRate != null) {
      _exchangeRate = double.tryParse(savedRate) ?? 152.0;
    }
    notifyListeners();
  }

  // دالة لتحديث سعر الصرف في الذاكرة عند تغييره من الإعدادات
  void updateExchangeRate(double newRate) {
    _exchangeRate = newRate;
    notifyListeners();
  }

  Future<void> addCategory(CategoryModel category) async { await DatabaseHelper().insertCategory(category); await loadData(); }
  Future<void> updateCategory(CategoryModel category) async { await DatabaseHelper().updateCategory(category); await loadData(); }
  Future<void> addTransaction(TransactionModel transaction) async { await DatabaseHelper().insertTransaction(transaction); await loadData(); }
  Future<void> updateTransaction(TransactionModel transaction) async { await DatabaseHelper().updateTransaction(transaction); await loadData(); }
  Future<void> deleteTransaction(int id) async { await DatabaseHelper().deleteTransaction(id); await loadData(); }
  Future<void> deleteCategory(int id) async { await DatabaseHelper().deleteCategory(id); await loadData(); }

  double calculateCategoryProfit(CategoryModel category) {
    double totalProfit = 0.0;
    final catTransactions = _transactions.where((t) => t.categoryId == category.id && t.type == 'deposit');

    for (var t in catTransactions) {
      if (category.profitType == 'unit') {
        totalProfit += (t.quantity * category.profitValue);
      } else {
        totalProfit += ((t.amount / category.amountBase) * category.profitValue);
      }
    }
    final catWithdraws = _transactions.where((t) => t.categoryId == category.id && t.type == 'withdraw');
    for (var t in catWithdraws) {
      totalProfit -= t.amount;
    }
    return totalProfit;
  }

  double calculateCategorySavings(CategoryModel category) {
    double totalDepositsProfit = 0.0;
    final catDeposits = _transactions.where((t) => t.categoryId == category.id && t.type == 'deposit');
    for (var t in catDeposits) {
      if (category.profitType == 'unit') {
        totalDepositsProfit += (t.quantity * category.profitValue);
      } else {
        totalDepositsProfit += ((t.amount / category.amountBase) * category.profitValue);
      }
    }
    return totalDepositsProfit * 0.20;
  }

  // ✅ الدالة المعدلة للحصالة مع التحويل التلقائي
  Map<String, double> getGeneralPiggyBank() {
    double oldLiraRaw = 0, newLiraRaw = 0, usdRaw = 0;
    
    // 1. جمع كل الإيداعات وطرح السحوبات لكل عملة (بشكل خام)
    for (var tx in _transactions) {
      double amount = tx.type == 'deposit' ? tx.amount : -tx.amount;
      
      if (tx.type == 'deposit') {
        final cat = _categories.firstWhere((c) => c.id == tx.categoryId);
        double profit = cat.profitType == 'unit' ? (tx.quantity * cat.profitValue) : ((tx.amount / cat.amountBase) * cat.profitValue);
        amount -= (profit * 0.20); // خصم التوفير
      }

      if (tx.currency == 'ل.س جديدة') newLiraRaw += amount;
      else if (tx.currency == 'ل.س قديمة') oldLiraRaw += amount;
      else if (tx.currency == 'دولار') usdRaw += amount;
    }

    // 2. التحويل التلقائي: القديمة ÷ 10 = جديدة
    double convertedOldToNew = oldLiraRaw / 10.0;
    
    // 3. مجموع الليرة الجديدة (الجديدة الأصلية + القديمة المحولة)
    double totalNewLira = newLiraRaw + convertedOldToNew;
    
    // 4. حساب الدولار (إجمالي الليرة الجديدة ÷ سعر الصرف)
    double totalUsd = (totalNewLira / _exchangeRate) + usdRaw;

    return {
      'ل.س قديمة': oldLiraRaw,
      'ل.س جديدة': totalNewLira, // رح تعرض المجموع الجديد
      'دولار': totalUsd,
    };
  }

  double getTotalSavings() {
    double total = 0;
    for (var cat in _categories) {
      total += calculateCategorySavings(cat);
    }
    return total;
  }
}
