import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../providers/category_provider.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _nameCtrl = TextEditingController();
  final _barcodeCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  String _currency = 'دولار';
  String _unit = 'قطعة';

  void _save() async {
    if (_nameCtrl.text.isEmpty || _priceCtrl.text.isEmpty) return;
    final catProv = Provider.of<CategoryProvider>(context, listen: false);
    final prodProv = Provider.of<ProductProvider>(context, listen: false);

    await prodProv.addProduct(
      name: _nameCtrl.text,
      barcode: _barcodeCtrl.text,
      quantity: double.tryParse(_qtyCtrl.text) ?? 0,
      unitName: _unit,
      price: double.tryParse(_priceCtrl.text) ?? 0,
      currency: _currency,
      currentExchangeRate: catProv.exchangeRate,
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إضافة منتج جديد')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'اسم المنتج')),
            const SizedBox(height: 10),
            TextField(controller: _barcodeCtrl, decoration: const InputDecoration(labelText: 'الباركود (اختياري)')),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TextField(controller: _qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الكمية'))),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _unit,
                    items: ['قطعة', 'كيلو', 'كرتونة', 'علبة'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v) => setState(() => _unit = v!),
                    decoration: const InputDecoration(labelText: 'الوحدة'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TextField(controller: _priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سعر الشراء'))),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _currency,
                    items: ['دولار', 'ل.س جديدة', 'ل.س قديمة'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v) => setState(() => _currency = v!),
                    decoration: const InputDecoration(labelText: 'العملة'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _save, style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan, padding: const EdgeInsets.all(15)), child: const Text('حفظ المنتج (مع الحماية)', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }
}
