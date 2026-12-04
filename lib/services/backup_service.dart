import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';

class BackupService {
  Future<void> exportData(BuildContext context) async {
    try {
      final db = DatabaseHelper();
      final cats = await db.getCategories();
      final txs = await db.getTransactions();

      List<List<dynamic>> catRows = [['id', 'name', 'currency', 'profit_type', 'unit_name', 'profit_value', 'amount_base']];
      for (var c in cats) catRows.add([c.id, c.name, c.currency, c.profitType, c.unitName, c.profitValue, c.amountBase]);

      List<List<dynamic>> txRows = [['id', 'category_id', 'type', 'amount', 'paid_amount', 'quantity', 'currency', 'date', 'note', 'priority', 'person_name', 'payment_status']];
      for (var t in txs) txRows.add([t.id, t.categoryId, t.type, t.amount, t.paidAmount, t.quantity, t.currency, t.date.toIso8601String(), t.note, t.priority, t.personName, t.paymentStatus]);

      final dir = await getTemporaryDirectory();
      final catFile = File('${dir.path}/categories_backup.csv');
      final txFile = File('${dir.path}/transactions_backup.csv');

      await catFile.writeAsString(const ListToCsvConverter().convert(catRows));
      await txFile.writeAsString(const ListToCsvConverter().convert(txRows));

      // فتح نافذة المشاركة (بتقدر تحفظهم بملفات التلفون أو تبعتهن عالواتساب)
      await Share.shareXFiles([XFile(catFile.path), XFile(txFile.path)], subject: 'نسخة احتياطية - حصالتي الذكية');
      
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ في التصدير: $e')));
    }
  }

  Future<void> importData(BuildContext context) async {
    try {
      // اختيار ملفات CSV
      FilePickerResult? result = await FilePicker.platform.pickFiles(allowMultiple: true, type: FileType.any);
      
      if (result != null && result.files.isNotEmpty) {
        final db = DatabaseHelper();
        await db.clearAllData();
        
        for (var file in result.files) {
          if (file.path == null) continue;
          final csvString = File(file.path!).readAsStringSync();
          List<List<dynamic>> rows = const CsvToListConverter().convert(csvString);
          
          if (file.name.contains('categories')) {
            for (var i = 1; i < rows.length; i++) {
              var row = rows[i];
              await db.insertCategoryWithId(CategoryModel(
                id: row[0] as int, name: row[1].toString(), currency: row[2].toString(),
                profitType: row[3].toString(), unitName: row[4].toString(),
                profitValue: (row[5] as num).toDouble(), amountBase: (row[6] as num).toDouble(),
              ));
            }
          } else if (file.name.contains('transactions')) {
            for (var i = 1; i < rows.length; i++) {
              var row = rows[i];
              await db.insertTransactionWithId(TransactionModel(
                id: row[0] as int, categoryId: row[1] as int, type: row[2].toString(),
                amount: (row[3] as num).toDouble(), paidAmount: (row[4] as num).toDouble(),
                quantity: (row[5] as num).toDouble(), currency: row[6].toString(), 
                date: DateTime.parse(row[7].toString()), note: row[8].toString(), 
                priority: row[9].toString(), personName: row[10].toString(), paymentStatus: row[11].toString(),
              ));
            }
          }
        }
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم استيراد البيانات بنجاح!')));
      }
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ في الاستيراد: $e')));
    }
  }
}
