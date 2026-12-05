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

      // الحفظ في مجلد التحميلات أو مجلد التطبيق
      Directory dir;
      if (Platform.isAndroid) {
        dir = Directory('/storage/emulated/0/Download/ChadAVS_Backup');
        if (!await dir.exists()) await dir.create(recursive: true);
      } else {
        dir = await getApplicationDocumentsDirectory();
      }

      final catFile = File('${dir.path}/categories_backup.csv');
      final txFile = File('${dir.path}/transactions_backup.csv');

      await catFile.writeAsString(const ListToCsvConverter().convert(catRows));
      await txFile.writeAsString(const ListToCsvConverter().convert(txRows));

      if (context.mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('تم التصدير بنجاح'),
            content: Text('تم حفظ الملفات في المسار:\n\n${dir.path}\n\nيمكنك أيضاً مشاركتها الآن.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('حسناً')),
              TextButton(
                onPressed: () {
                  Share.shareXFiles([XFile(catFile.path), XFile(txFile.path)], subject: 'نسخة احتياطية');
                  Navigator.pop(ctx);
                },
                child: const Text('مشاركة الملفات'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    }
  }

  Future<void> importData(BuildContext context) async {
    try {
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
                id: int.tryParse(row[0].toString()), name: row[1].toString(), currency: row[2].toString(),
                profitType: row[3].toString(), unitName: row[4].toString(),
                profitValue: double.tryParse(row[5].toString()) ?? 0, amountBase: double.tryParse(row[6].toString()) ?? 1000,
              ));
            }
          } else if (file.name.contains('transactions')) {
            for (var i = 1; i < rows.length; i++) {
              var row = rows[i];
              await db.insertTransactionWithId(TransactionModel(
                id: int.tryParse(row[0].toString()), categoryId: int.tryParse(row[1].toString()) ?? 0, type: row[2].toString(),
                amount: double.tryParse(row[3].toString()) ?? 0, paidAmount: double.tryParse(row[4].toString()) ?? 0,
                quantity: double.tryParse(row[5].toString()) ?? 0, currency: row[6].toString(), 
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
