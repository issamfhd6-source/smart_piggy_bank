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

  Future<void> updateCategory(CategoryModel category) async {
    await DatabaseHelper().updateCategory(category);
    await loadData();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    await DatabaseHelper().insertTransaction(transaction);
    await loadData();
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    await DatabaseHelper().updateTransaction(transaction);
    await loadData();
  }

  Future<void> deleteTransaction(int id) async {
    await DatabaseHelper().deleteTransaction(id);
    await loadData();
  }

  Future<void> deleteCategory(int id) async {
    await DatabaseHelper().deleteCategory(id);
    await loadData();
  }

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

  double calculateCategorySavings(CategoryModel category) {
    return calculateCategoryProfit(category) * 0.20;
  }

  Map<String, double> getGeneralPiggyBank() {
    double newLira = 0, oldLira = 0, usd = 0;
    for (var tx in _transactions) {
      double amount = tx.type == 'deposit' ? tx.amount : -tx.amount;
      if (tx.type == 'deposit') {
        final cat = _categories.firstWhere((c) => c.id == tx.categoryId, orElse: () => _categories.first);
        amount -= (calculateCategoryProfit(cat) * 0.20); 
      }
      if (tx.currency == 'ل.س جديدة') newLira += amount;
      else if (tx.currency == 'ل.س قديمة') oldLira += amount;
      else if (tx.currency == 'دولار') usd += amount;
    }
    return {'ل.س جديدة': newLira, 'ل.س قديمة': oldLira, 'دولار': usd};
  }
}
