import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/category_provider.dart'; 
import '../data/database_helper.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _rateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    _rateController.text = settings.exchangeRate.toString();
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مسح البيانات'),
        content: const Text('هل أنت متأكد أنك تريد مسح جميع الأصناف والعمليات؟ لا يمكن التراجع عن هذا الإجراء!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx); 
              await DatabaseHelper().clearAllData(); 
              if (context.mounted) {
                await Provider.of<CategoryProvider>(context, listen: false).loadData(); 
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم مسح جميع البيانات بنجاح')));
              }
            },
            child: const Text('نعم، امسح', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات والنسخ الاحتياطي')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView( // استخدمت ListView بدل Column عشان لو الشاشة صغيرة ينزل التمرير
          children: [
            TextField(
              controller: _rateController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'سعر صرف الدولار مقابل الليرة الجديدة',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                final newRate = double.tryParse(_rateController.text) ?? 152.0;
                settings.updateExchangeRate(newRate);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ سعر الصرف')));
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00ADB5)),
              child: const Text('حفظ سعر الصرف'),
            ),
            const Divider(height: 40, color: Colors.grey),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('سيتم تفعيل تصدير النسخة الاحتياطية قريباً')));
              },
              icon: const Icon(Icons.download),
              label: const Text('تصدير نسخة احتياطية (CSV)'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('سيتم تفعيل استيراد النسخة الاحتياطية قريباً')));
              },
              icon: const Icon(Icons.upload),
              label: const Text('استيراد نسخة احتياطية'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            ),
            const SizedBox(height: 30), // مسافة
            // زر المسح النهائي (هذا اللي كان ناقص)
            ElevatedButton.icon(
              onPressed: () => _confirmDelete(context),
              icon: const Icon(Icons.delete_forever),
              label: const Text('مسح جميع البيانات نهائياً'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            ),
          ],
        ),
      ),
    );
  }
}
