import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../data/database_helper.dart';

class CategoryProvider with ChangeNotifier {
  List<CategoryModel> _categories = [];
  List<TransactionModel> _transactions = [];
  double _exchangeRate = 152.0; 
  
  List<CategoryModel> get categories => _categories;
  List<TransactionModel> get transactions => _transactions;
  double get exchangeRate => _exchangeRate;

  Future<void> loadData() async {
    _categories = await DatabaseHelper().getCategories();
    _transactions = await DatabaseHelper().getTransactions();
    final savedRate = await DatabaseHelper().getSetting('exchange_rate');
    if (savedRate != null) _exchangeRate = double.tryParse(savedRate) ?? 152.0;
    notifyListeners();
  }

  void updateExchangeRate(double newRate) { _exchangeRate = newRate; notifyListeners(); }

  Future<void> addCategory(CategoryModel category) async { await DatabaseHelper().insertCategory(category); await loadData(); }
  Future<void> updateCategory(CategoryModel category) async { await DatabaseHelper().updateCategory(category); await loadData(); }
  Future<void> addTransaction(TransactionModel transaction) async { await DatabaseHelper().insertTransaction(transaction); await loadData(); }
  Future<void> updateTransaction(TransactionModel transaction) async { await DatabaseHelper().updateTransaction(transaction); await loadData(); }
  Future<void> deleteTransaction(int id) async { await DatabaseHelper().deleteTransaction(id); await loadData(); }
  Future<void> deleteCategory(int id) async { await DatabaseHelper().deleteCategory(id); await loadData(); }

  // حساب رصيد الصنف (إيداعات - سحوبات) بدون سالب
  double getCategoryBalance(int categoryId) {
    if (categoryId == -1) return getAvailableSavings(); 
    double totalDeposits = 0;
    double totalWithdraws = 0;
    for (var t in _transactions) {
      if (t.categoryId == categoryId) {
        if (t.type == 'deposit') totalDeposits += t.amount;
        if (t.type == 'withdraw') totalWithdraws += t.amount;
      }
    }
    double balance = totalDeposits - totalWithdraws;
    return balance < 0 ? 0 : balance; 
  }

  // حساب التوفير (20% من الأرباح ناقص المسحوب)
  double calculateCategorySavings(CategoryModel category) {
    if (category.id == -1 || category.id == -2) return 0; 
    double totalDepositsProfit = 0.0;
    final catDeposits = _transactions.where((t) => t.categoryId == category.id && t.type == 'deposit');
    for (var t in catDeposits) {
      if (category.profitType == 'unit') totalDepositsProfit += (t.quantity * category.profitValue);
      else totalDepositsProfit += ((t.amount / category.amountBase) * category.profitValue);
    }
    return totalDepositsProfit * 0.20;
  }

  double getAvailableSavings() {
    double totalSavingsAccumulated = 0;
    for (var t in _transactions.where((t) => t.categoryId > 0 && t.type == 'deposit')) {
      final cat = _categories.firstWhere((c) => c.id == t.categoryId, orElse: () => _categories.first);
      double profit = 0;
      if (cat.profitType == 'unit') profit = t.quantity * cat.profitValue;
      else profit = (t.amount / cat.amountBase) * cat.profitValue;
      totalSavingsAccumulated += (profit * 0.20);
    }
    double savingsWithdraws = 0;
    for (var t in _transactions.where((t) => t.categoryId == -1 && t.type == 'withdraw')) {
      savingsWithdraws += t.amount;
    }
    double finalSavings = totalSavingsAccumulated - savingsWithdraws;
    return finalSavings < 0 ? 0 : finalSavings; 
  }

  // الربط: الحصالة العامة = (إيداعات - سحوبات) - التوفير
  Map<String, String> getGeneralPiggyBank() {
    double oldLira = 0, newLira = 0, usd = 0;
    for (var tx in _transactions) {
      if (tx.categoryId == -1) continue; // التوفير منفصل
      double amount = tx.type == 'deposit' ? tx.amount : -tx.amount;
      if (tx.currency == 'ل.س جديدة') newLira += amount;
      else if (tx.currency == 'ل.س قديمة') oldLira += amount;
      else if (tx.currency == 'دولار') usd += amount;
    }
    
    // سحب مبلغ التوفير من الحصالة
    double totalSavings = getAvailableSavings();
    newLira -= totalSavings;

    if (newLira < 0) newLira = 0;
    if (oldLira < 0) oldLira = 0;
    if (usd < 0) usd = 0;

    double convertedOldToNew = oldLira / 100.0;
    double totalNewLira = newLira + convertedOldToNew;
    double totalUsd = (totalNewLira / _exchangeRate) + usd;
    
    return {
      'ل.س قديمة': oldLira.toStringAsFixed(2), 
      'ل.س جديدة': totalNewLira.toStringAsFixed(2), 
      'دولار': totalUsd.toStringAsFixed(2)
    };
  }
}
