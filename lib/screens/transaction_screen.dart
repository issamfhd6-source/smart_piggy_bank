import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import 'calculator_screen.dart';

class TransactionScreen extends StatefulWidget {
  final TransactionModel? transactionToEdit;
  final String initialType;
  final int? initialCategoryId;

  const TransactionScreen({super.key, this.transactionToEdit, this.initialType = 'deposit', this.initialCategoryId});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  late String _type;
  String _priority = 'عادية';
  int? _selectedCatId;
  final _amountController = TextEditingController();
  final _qtyController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    _selectedCatId = widget.initialCategoryId;
    
    if (widget.transactionToEdit != null) {
      _type = widget.transactionToEdit!.type;
      _priority = widget.transactionToEdit!.priority;
      _selectedCatId = widget.transactionToEdit!.categoryId;
      _amountController.text = widget.transactionToEdit!.amount.toString();
      _qtyController.text = widget.transactionToEdit!.quantity.toString();
      _noteController.text = widget.transactionToEdit!.note;
    }
  }

  void _save() async {
    if (_selectedCatId == null || _amountController.text.isEmpty) return;
    final provider = Provider.of<CategoryProvider>(context, listen: false);
    
    double requestedAmount = double.tryParse(_amountController.text) ?? 0;
    if (requestedAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الرجاء إدخال مبلغ صحيح أكبر من صفر'), backgroundColor: Colors.red));
      return; 
    }

    // 🛑 المنطق الذكي للسحب
    if (_type == 'withdraw') {
      double availableInCat = provider.getCategoryBalance(_selectedCatId!);
      
      // إذا كان المطلوب أكبر من المتوفر
      if (requestedAmount > availableInCat) {
        double shortfall = requestedAmount - availableInCat;
        
        // إذا الرصيد صفر، أو المبلغ المطلوب أكبر من المتوفر
        _showShortfallDialog(provider, _selectedCatId!, availableInCat, shortfall, requestedAmount);
        return; // نوقف الحفظ العادي ونروح للنافذة الذكية
      }
    }

    // إذا المبلغ يكفي أو كان إيداع
    _executeSave(_selectedCatId!, requestedAmount, _type, _priority);
    if (mounted) Navigator.pop(context);
  }

  // نافذة السحب الذكي
  void _showShortfallDialog(CategoryProvider provider, int currentCatId, double availableInCat, double shortfall, double totalRequested) {
    int? secondCatId;
    
    // جلب الأصناف التانية اللي فيها رصيد
    final availableCategories = provider.categories.where((c) => c.id != currentCatId && c.id != -1 && provider.getCategoryBalance(c.id!) > 0).toList();

    // إذا ما في صنف تاني فيه رصيد
    if (availableCategories.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('الرصيد غير كافٍ'),
          content: Text('الرصيد المتوفر في هذا الصنف هو ${availableInCat.toStringAsFixed(2)} فقط.\nولا يوجد لديك أي صنف آخر يحتوي على رصيد.\nالمبلغ الناقص: ${shortfall.toStringAsFixed(2)}'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('حسناً', style: TextStyle(color: Colors.cyanAccent))),
          ],
        ),
      );
      return;
    }

    // إذا في أصناف تانية، نطلع نافذة نختار منها
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('سحب ذكي'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('رصيد الصنف الحالي هو ${availableInCat.toStringAsFixed(2)}.\nينقصك: ${shortfall.toStringAsFixed(2)}.\n\nاختر صنفاً آخر لسحب المبلغ الناقص منه:'),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2C),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.cyanAccent),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    hint: const Text('اختر الصنف', style: TextStyle(color: Colors.grey)),
                    dropdownColor: const Color(0xFF2A2A3C),
                    items: availableCategories.map((c) => DropdownMenuItem(
                      value: c.id, 
                      child: Text('${c.name} (المتاح: ${provider.getCategoryBalance(c.id!).toStringAsFixed(2)})', style: const TextStyle(color: Colors.white))
                    )).toList(),
                    onChanged: (v) => secondCatId = v,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء', style: TextStyle(color: Colors.grey))),
          TextButton(
            onPressed: () {
              if (secondCatId == null) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الرجاء اختيار صنف أولاً')));
                return;
              }
              Navigator.pop(ctx);
              
              // التنفيذ الذكي: نسحب اللي متوفر بالأول، والباقي من الثاني
              if (availableInCat > 0) {
                _executeSave(currentCatId, availableInCat, 'withdraw', _priority);
              }
              _executeSave(secondCatId!, shortfall, 'withdraw', _priority);
              
              if (mounted) Navigator.pop(context); // نرجع للشاشة الرئيسية
            },
            child: const Text('تأكيد السحب', style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // دالة الحفظ الأساسية
  void _executeSave(int catId, double amount, String type, String priority) async {
    final provider = Provider.of<CategoryProvider>(context, listen: false);
    final cat = provider.categories.firstWhere((c) => c.id == catId, orElse: () => CategoryModel(id: -1, name: 'صندوق التوفير', currency: 'ل.س جديدة', profitType: 'unit', profitValue: 0));

    final tx = TransactionModel(
      id: widget.transactionToEdit?.id,
      categoryId: catId, 
      type: type,
      amount: amount,
      paidAmount: amount, 
      quantity: double.tryParse(_qtyController.text) ?? 0,
      currency: cat.currency, 
      date: DateTime.now(),
      note: _noteController.text, 
      priority: priority,
      personName: '', 
      paymentStatus: 'نقدي', 
    );

    if (widget.transactionToEdit == null) {
      provider.addTransaction(tx);
    } else {
      provider.updateTransaction(tx);
    }
  }

  void _openCalculator() async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const CalculatorScreen()));
    if (result != null && result > 0) setState(() => _amountController.text = result.toString());
  }

  Widget _buildStyledDropdown(String label, String value, List<String> items, Function(String?) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A3C),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white24),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color(0xFF2A2A3C),
          icon: const Icon(Icons.arrow_drop_down, color: Colors.cyanAccent),
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(color: Colors.white)))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<CategoryModel> categories = List.from(Provider.of<CategoryProvider>(context).categories);
    if (!categories.any((c) => c.id == -1)) {
      categories.add(CategoryModel(id: -1, name: 'صندوق التوفير', currency: 'ل.س جديدة', profitType: 'unit', profitValue: 0));
    }

    final provider = Provider.of<CategoryProvider>(context);
    final selectedCat = _selectedCatId != null ? categories.firstWhere((c) => c.id == _selectedCatId, orElse: () => categories.first) : null;
    
    double available = 0;
    if (selectedCat != null) {
      available = provider.getCategoryBalance(selectedCat.id!);
    }
    
    return Scaffold(
      appBar: AppBar(title: Text(widget.transactionToEdit == null ? 'عملية جديدة' : 'تعديل العملية')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _buildStyledDropdown(
              'نوع العملية', 
              _type == 'deposit' ? 'إيداع / مبيعات' : 'سحب / مصروفات', 
              ['إيداع / مبيعات', 'سحب / مصروفات'], 
              (v) => setState(() => _type = v == 'إيداع / مبيعات' ? 'deposit' : 'withdraw')
            ),
            Container(
              margin: const EdgeInsets.only(bottom: 15),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A3C),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white24),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _selectedCatId,
                  isExpanded: true,
                  hint: const Text('اختر الصنف', style: TextStyle(color: Colors.grey)),
                  dropdownColor: const Color(0xFF2A2A3C),
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.cyanAccent),
                  items: categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, style: const TextStyle(color: Colors.white)))).toList(),
                  onChanged: (v) => setState(() => _selectedCatId = v),
                ),
              ),
            ),
            if (selectedCat != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 15, right: 5),
                child: Text('الرصيد المتاح: ${available.toStringAsFixed(2)} ${selectedCat.currency}', style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
              ),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'المبلغ الإجمالي',
                filled: true,
                fillColor: const Color(0xFF2A2A3C),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                suffixIcon: IconButton(icon: const Icon(Icons.calculate, color: Colors.cyanAccent), onPressed: _openCalculator),
              ),
            ),
            const SizedBox(height: 15),
            if (_type == 'withdraw')
              _buildStyledDropdown('الأولوية', _priority, ['ضروريات', 'عادية', 'كماليات'], (v) => setState(() => _priority = v!)),
            if (_type == 'deposit')
              TextField(
                controller: _qtyController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'الكمية المباعة (اختياري)',
                  filled: true,
                  fillColor: const Color(0xFF2A2A3C),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                ),
              ),
            const SizedBox(height: 15),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: 'ملاحظات (سبب السحب أو الإيداع)',
                filled: true,
                fillColor: const Color(0xFF2A2A3C),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: _type == 'deposit' ? Colors.green : Colors.red, 
                padding: const EdgeInsets.all(15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
              ),
              child: const Text('تأكيد وحفظ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
