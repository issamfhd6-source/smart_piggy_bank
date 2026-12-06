import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../models/debt_model.dart';
import '../models/debt_payment_model.dart';
import '../data/database_helper.dart';

class CategoryProvider with ChangeNotifier {
  List<CategoryModel> _categories = [];
  List<TransactionModel> _transactions = [];
  List<DebtModel> _debts = [];
  double _exchangeRate = 152.0;
  
  List<CategoryModel> get categories => _categories;
  List<TransactionModel> get transactions => _transactions;
  List<DebtModel> get debts => _debts;
  double get exchangeRate => _exchangeRate;

  Future<void> loadData() async {
    _categories = await DatabaseHelper().getCategories();
    _transactions = await DatabaseHelper().getTransactions();
    _debts = await DatabaseHelper().getDebts();
    final savedRate = await DatabaseHelper().getSetting('exchange_rate');
    if (savedRate != null) _exchangeRate = double.tryParse(savedRate) ?? 152.0;
    notifyListeners();
  }

  void updateExchangeRate(double newRate) { _exchangeRate = newRate; notifyListeners(); }

  Future<void> addCategory(CategoryModel c) async { await DatabaseHelper().insertCategory(c); await loadData(); }
  Future<void> updateCategory(CategoryModel c) async { await DatabaseHelper().updateCategory(c); await loadData(); }
  Future<void> deleteCategory(int id) async { await DatabaseHelper().deleteCategory(id); await loadData(); }
  Future<void> addTransaction(TransactionModel t) async { await DatabaseHelper().insertTransaction(t); await loadData(); }
  Future<void> updateTransaction(TransactionModel t) async { await DatabaseHelper().updateTransaction(t); await loadData(); }
  Future<void> deleteTransaction(int id) async { await DatabaseHelper().deleteTransaction(id); await loadData(); }
  Future<void> addDebt(DebtModel d) async { await DatabaseHelper().insertDebt(d); await loadData(); }
  Future<void> deleteDebt(int id) async { await DatabaseHelper().deleteDebt(id); await loadData(); }
  Future<void> addDebtPayment(DebtPaymentModel p) async { await DatabaseHelper().insertDebtPayment(p); await loadData(); }

  // ✅ 1. حساب رصيد الصنف (كانت ناقصة بالرسالة السابقة)
  double getCategoryBalance(int categoryId) {
    if (categoryId == -1) return getAvailableSavings(); 
    if (categoryId == -2) {
      double bal = 0;
      for (var t in _transactions.where((t) => t.categoryId == -2)) { bal += (t.type == 'deposit' ? t.amount : -t.amount); }
      return bal < 0 ? 0 : bal;
    }

    double deposits = 0;
    double withdraws = 0;
    for (var t in _transactions.where((t) => t.categoryId == categoryId)) {
      if (t.type == 'deposit') deposits += t.amount;
      if (t.type == 'withdraw') withdraws += t.amount;
    }
    double bal = deposits - withdraws;
    return bal < 0 ? 0 : bal;
  }

  // ✅ 2. حساب التوفير للصنف (بناءً على آلية الربح)
  double calculateCategorySavings(CategoryModel category) {
    if (category.id == -1) return 0; 
    double totalSavings = 0.0;
    
    for (var t in _transactions.where((t) => t.categoryId == category.id && t.type == 'deposit')) {
      if (category.profitType == 'unit') {
        totalSavings += (t.quantity * category.profitValue) * 0.20;
      } else if (category.profitType == 'amount') {
        totalSavings += ((t.amount / category.amountBase) * category.profitValue) * 0.20;
      } else if (category.profitType == 'percentage') {
        totalSavings += t.amount * (category.profitValue / 100);
      }
    }
    return totalSavings;
  }

  // ✅ 3. إجمالي التوفير المتاح
  double getAvailableSavings() {
    double totalSavingsAccumulated = 0;
    for (var cat in _categories) { totalSavingsAccumulated += calculateCategorySavings(cat); }
    double savingsWithdraws = 0;
    for (var t in _transactions.where((t) => t.categoryId == -1 && t.type == 'withdraw')) { savingsWithdraws += t.amount; }
    double finalSavings = totalSavingsAccumulated - savingsWithdraws;
    return finalSavings < 0 ? 0 : finalSavings; 
  }

  // ✅ 4. المعادلة الذهبية للحصالة العامة
  Map<String, String> getGeneralPiggyBank() {
    double netNewLira = 0; 
    
    // الأصناف والعمليات
    for (var tx in _transactions) {
      if (tx.categoryId == -1) continue; 
      double amount = tx.type == 'deposit' ? tx.amount : -tx.amount;
      
      if (tx.currency == 'ل.س جديدة') netNewLira += amount;
      else if (tx.currency == 'ل.س قديمة') netNewLira += (amount / 100); 
      else if (tx.currency == 'دولار') netNewLira += (amount * _exchangeRate); 
    }

    // الديون
    for (var debt in _debts) {
      double netAmount = debt.totalAmount; 
      double debtEffect = debt.type == 'عليي' ? netAmount : -netAmount;
      
      if (debt.currency == 'ل.س جديدة') netNewLira += debtEffect;
      else if (debt.currency == 'ل.س قديمة') netNewLira += (debtEffect / 100);
      else if (debt.currency == 'دولار') netNewLira += (debtEffect * _exchangeRate);
    }

    if (netNewLira < 0) netNewLira = 0;

    return {
      'ل.س قديمة': (netNewLira * 100).toStringAsFixed(2), 
      'ل.س جديدة': netNewLira.toStringAsFixed(2), 
      'دولار': (netNewLira / _exchangeRate).toStringAsFixed(2)
    };
  }
}
