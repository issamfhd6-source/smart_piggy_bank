import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../data/database_helper.dart';

class CategoryProvider with ChangeNotifier {
  List<CategoryModel> _categories = [];
  List<TransactionModel> _transactions = [];
  
  List<CategoryModel> get categories => _categories;
  List<TransactionModel> get transactions => _transactions;

  Future<void> loadData() async {
    _categories = await DatabaseHelper().getCategories();
    _transactions = await DatabaseHelper().getTransactions();
    notifyListeners();
  }

  Future<void> addCategory(CategoryModel category) async {
    await DatabaseHelper().insertCategory(category);
    await loadData();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    await DatabaseHelper().insertTransaction(transaction);
    await loadData();
  }

  Future<void> deleteTransaction(int id) async {
    await DatabaseHelper().deleteTransaction(id);
    await loadData();
  }

  // حساب ربح الصنف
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
    return totalProfit;
  }

  // حساب توفير 20%
  double calculateCategorySavings(CategoryModel category) {
    return calculateCategoryProfit(category) * 0.20;
  }

  // حساب إجمالي الأرباح لكل عملة (للعرض بالشاشة الرئيسية)
  Map<String, double> getTotalProfitsByCurrency() {
    double newLira = 0, oldLira = 0, usd = 0;
    for (var cat in _categories) {
      double profit = calculateCategoryProfit(cat);
      if (cat.currency == 'ل.س جديدة') newLira += profit;
      else if (cat.currency == 'ل.س قديمة') oldLira += profit;
      else if (cat.currency == 'دولار') usd += profit;
    }
    return {'ل.س جديدة': newLira, 'ل.س قديمة': oldLira, 'دولار': usd};
  }
}
