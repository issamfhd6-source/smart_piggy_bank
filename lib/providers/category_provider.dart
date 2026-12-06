import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../models/debt_model.dart';
import '../models/debt_payment_model.dart';
import '../data/database_helper.dart'; // <--- هاد كان ناقص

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

  // --- دوال الحفظ والحذف ---
  Future<void> addCategory(CategoryModel c) async { await DatabaseHelper().insertCategory(c); await loadData(); }
  Future<void> updateCategory(CategoryModel c) async { await DatabaseHelper().updateCategory(c); await loadData(); }
  Future<void> deleteCategory(int id) async { await DatabaseHelper().deleteCategory(id); await loadData(); }
  Future<void> addTransaction(TransactionModel t) async { await DatabaseHelper().insertTransaction(t); await loadData(); }
  Future<void> updateTransaction(TransactionModel t) async { await DatabaseHelper().updateTransaction(t); await loadData(); }
  Future<void> deleteTransaction(int id) async { await DatabaseHelper().deleteTransaction(id); await loadData(); }
  Future<void> addDebt(DebtModel d) async { await DatabaseHelper().insertDebt(d); await loadData(); }
  Future<void> deleteDebt(int id) async { await DatabaseHelper().deleteDebt(id); await loadData(); }
  Future<void> addDebtPayment(DebtPaymentModel p) async { await DatabaseHelper().insertDebtPayment(p); await loadData(); }

  // 1️⃣ حساب رصيد الصنف
  double getCategoryBalance(int categoryId) {
    if (categoryId == -1) return getAvailableSavings(); 
    if (categoryId == -2) {
      // إذا كان "إيراد مباشر" (ما بيدخل توفير)، منجمع العمليات تبعتو
      double bal = 0;
      for (var t in _transactions.where((t) => t.categoryId == -2)) {
        bal += (t.type == 'deposit' ? t.amount : -t.amount);
      }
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

  // 2️⃣ حساب التوفير لصنف معين (20%)
  double calculateCategorySavings(CategoryModel category) {
    if (category.id == -1 || category.id == -2) return 0; 
    double totalDepositsProfit = 0.0;
    for (var t in _transactions.where((t) => t.categoryId == category.id && t.type == 'deposit')) {
      if (category.profitType == 'unit') totalDepositsProfit += (t.quantity * category.profitValue);
      else totalDepositsProfit += ((t.amount / category.amountBase) * category.profitValue);
    }
    return totalDepositsProfit * 0.20;
  }

  // 3️⃣ حساب إجمالي التوفير المتاح
  double getAvailableSavings() {
    double totalSavingsAccumulated = 0;
    for (var cat in _categories) {
      totalSavingsAccumulated += calculateCategorySavings(cat);
    }
    double savingsWithdraws = 0;
    for (var t in _transactions.where((t) => t.categoryId == -1 && t.type == 'withdraw')) {
      savingsWithdraws += t.amount;
    }
    double finalSavings = totalSavingsAccumulated - savingsWithdraws;
    return finalSavings < 0 ? 0 : finalSavings; 
  }

  // 4️⃣ حساب الحصالة العامة (مربوطة بالديون وكل العملات)
  Map<String, String> getGeneralPiggyBank() {
    double newLira = 0, oldLira = 0, usd = 0;
    
    // أ. جمع وطرح كل العمليات (إيداع وسحب)
    for (var tx in _transactions) {
      if (tx.categoryId == -1) continue; // التوفير منفصل
      double amount = tx.type == 'deposit' ? tx.amount : -tx.amount;
      if (tx.currency == 'ل.س جديدة') newLira += amount;
      else if (tx.currency == 'ل.س قديمة') oldLira += amount;
      else if (tx.currency == 'دولار') usd += amount;
    }

    // ب. حساب الديون (الوارد بيزيد الحصالة، الصادر بينقصها)
    for (var debt in _debts) {
      double paid = 0;
      // (هنالك دالة لجلب الدفعات، بس للتبسيط هلق منحسبها من الداتا بيز لاحقاً)
      // القيمة الصافية للدين = المبلغ الكلي - المدفوع
      double netAmount = debt.totalAmount - paid; 
      
      // إذا كان "عليي" (استلمت فلوس)، بتزيد الحصالة
      // إذا كان "لي" (عطيت فلوس)، بتقل الحصالة
      double debtEffect = debt.type == 'عليي' ? netAmount : -netAmount;
      
      if (debt.currency == 'ل.س جديدة') newLira += debtEffect;
      else if (debt.currency == 'ل.س قديمة') oldLira += debtEffect;
      else if (debt.currency == 'دولار') usd += debtEffect;
    }

    // ج. طرح التوفير من الحصالة
    newLira -= getAvailableSavings();

    // د. منع القيم السالبة
    if (newLira < 0) newLira = 0;
    if (oldLira < 0) oldLira = 0;
    if (usd < 0) usd = 0;

    // هـ. التحويل للدولار (الليرة القديمة = 100 جديدة)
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
