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
  final _baseController = TextEditingController(text: '10');
  final _savingsController = TextEditingController(text: '20'); // نسبة التوفير الافتراضية
  String _currency = 'ل.س جديدة';
  String _profitType = 'amount'; 
  String _unitName = 'كيلو';

  @override
  void initState() {
    super.initState();
    if (widget.categoryToEdit != null) {
      _nameController.text = widget.categoryToEdit!.name;
      _valueController.text = widget.categoryToEdit!.profitValue.toString();
      _baseController.text = widget.categoryToEdit!.amountBase.toString();
      _savingsController.text = widget.categoryToEdit!.savingsPercentage.toString();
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
      amountBase: double.tryParse(_baseController.text) ?? 10,
      savingsPercentage: double.tryParse(_savingsController.text) ?? 20,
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
      appBar: AppBar(title: Text(widget.categoryToEdit == null ? 'إضافة صنف' : 'تعديل الصنف')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'اسم الصنف', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: _currency,
              decoration: const InputDecoration(labelText: 'العملة', border: OutlineInputBorder()),
              items: ['ل.س جديدة', 'ل.س قديمة', 'دولار'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _currency = v!),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: _profitType,
              decoration: const InputDecoration(labelText: 'آلية حساب الربح', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'amount', child: Text('مبلغ ثابت من قيمة أساسية (كل 10 بربح 3.5)')),
                DropdownMenuItem(value: 'unit', child: Text('ربح لكل وحدة (كيلو/صحن)')),
                DropdownMenuItem(value: 'percentage', child: Text('نسبة مئوية من الإيداع')),
              ],
              onChanged: (v) => setState(() => _profitType = v!),
            ),
            const SizedBox(height: 15),
            
            if (_profitType == 'unit')
              Padding(
                padding: const EdgeInsets.only(bottom: 15.0),
                child: TextField(
                  decoration: const InputDecoration(labelText: 'اسم الوحدة (كيلو، صحن)', border: OutlineInputBorder()),
                  onChanged: (v) => _unitName = v,
                  controller: TextEditingController(text: _unitName),
                ),
              ),

            if (_profitType == 'amount') ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _baseController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'القيمة الأساسية', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _valueController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'الربح', border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
            ] else ...[
              TextField(
                controller: _valueController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: _profitType == 'unit' ? 'ربح الوحدة' : 'نسبة الربح %',
                  border: const OutlineInputBorder(),
                ),
              ),
            ],

            const SizedBox(height: 15),
            // حقل نسبة التوفير
            TextField(
              controller: _savingsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'نسبة التوفير للصنف (%)', 
                border: OutlineInputBorder(),
                helperText: 'مثلاً 20% من الربح يذهب لصندوق التوفير',
              ),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00ADB5), padding: const EdgeInsets.all(15)),
              child: const Text('حفظ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
