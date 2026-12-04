import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../models/category_model.dart';

class AddCategoryScreen extends StatefulWidget {
  final CategoryModel? categoryToEdit;
  const AddCategoryScreen({super.key, this.categoryToEdit});

  @override
  State<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {
  final _nameController = TextEditingController();
  final _valueController = TextEditingController();
  String _currency = 'ل.س جديدة';
  String _profitType = 'unit';
  String _unitName = 'كيلو';

  @override
  void initState() {
    super.initState();
    if (widget.categoryToEdit != null) {
      _nameController.text = widget.categoryToEdit!.name;
      _valueController.text = widget.categoryToEdit!.profitValue.toString();
      _currency = widget.categoryToEdit!.currency;
      _profitType = widget.categoryToEdit!.profitType;
      _unitName = widget.categoryToEdit!.unitName;
    }
  }

  void _save() async {
    if (_nameController.text.isEmpty || _valueController.text.isEmpty) return;
    
    final cat = CategoryModel(
      id: widget.categoryToEdit?.id,
      name: _nameController.text,
      currency: _currency,
      profitType: _profitType,
      unitName: _unitName,
      profitValue: double.tryParse(_valueController.text) ?? 0,
    );

    if (widget.categoryToEdit == null) {
      await Provider.of<CategoryProvider>(context, listen: false).addCategory(cat);
    } else {
      await Provider.of<CategoryProvider>(context, listen: false).updateCategory(cat);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.categoryToEdit == null ? 'إضافة صنف جديد' : 'تعديل الصنف')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'اسم الصنف'),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _currency,
              items: ['ل.س جديدة', 'ل.س قديمة', 'دولار'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _currency = v!),
              decoration: const InputDecoration(labelText: 'العملة'),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _profitType,
              items: const [
                DropdownMenuItem(value: 'unit', child: Text('لكل وحدة (كيلو/صحن)')),
                DropdownMenuItem(value: 'amount', child: Text('لكل مبلغ (مثلاً 1000)')),
              ],
              onChanged: (v) => setState(() => _profitType = v!),
              decoration: const InputDecoration(labelText: 'طريقة حساب الربح'),
            ),
            const SizedBox(height: 10),
            if (_profitType == 'unit')
              TextField(
                decoration: const InputDecoration(labelText: 'اسم الوحدة (كيلو، صحن)'),
                onChanged: (v) => _unitName = v,
                controller: TextEditingController(text: _unitName),
              ),
            const SizedBox(height: 10),
            TextField(
              controller: _valueController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: _profitType == 'unit' ? 'ربح الوحدة' : 'الربح لكل 1000'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00ADB5)),
              child: Text(widget.categoryToEdit == null ? 'حفظ الصنف' : 'حفظ التعديلات'),
            ),
          ],
        ),
      ),
    );
  }
}
