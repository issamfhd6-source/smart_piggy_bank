import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/product_provider.dart';
import '../providers/category_provider.dart';
import '../models/invoice_model.dart';
import '../models/invoice_item_model.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final List<InvoiceItemModel> _cart = [];

  void _addToCart(prod, price) {
    setState(() {
      _cart.add(InvoiceItemModel(
        invoiceId: 0, // سيتم تحديثه لاحقاً
        productId: prod.id!,
        productName: prod.name,
        quantity: 1, // افتراضي 1
        unitPrice: price,
        currency: 'ل.س جديدة',
        totalPrice: price,
      ));
    });
  }

  void _saveInvoice() async {
    if (_cart.isEmpty) return;
    final catProv = Provider.of<CategoryProvider>(context, listen: false);
    final prodProv = Provider.of<ProductProvider>(context, listen: false);

    double totalNewLira = _cart.fold(0, (sum, item) => sum + item.totalPrice);
    
    final invoice = InvoiceModel(
      date: DateTime.now(),
      exchangeRateAtSale: catProv.exchangeRate,
      totalNewLira: totalNewLira,
      totalOldLira: totalNewLira * 100, // 1 جديدة = 100 قديمة
      totalUsd: totalNewLira / catProv.exchangeRate,
    );

    await prodProv.saveInvoice(invoice, _cart);
    if (mounted) {
      setState(() => _cart.clear());
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ الفاتورة بنجاح!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final catProv = Provider.of<CategoryProvider>(context);
    final prodProv = Provider.of<ProductProvider>(context);

    double total = _cart.fold(0, (sum, item) => sum + item.totalPrice);

    return Scaffold(
      appBar: AppBar(title: const Text('فاتورة جديدة (نقاط البيع)')),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: ListView.builder(
              itemCount: prodProv.products.length,
              itemBuilder: (ctx, i) {
                final prod = prodProv.products[i];
                final price = prodProv.getCurrentLiraPrice(prod, catProv.exchangeRate);
                return ListTile(
                  title: Text(prod.name),
                  subtitle: Text('${price.toStringAsFixed(2)} ل.س جديدة'),
                  trailing: IconButton(icon: const Icon(Icons.add_shopping_cart, color: Colors.cyan), onPressed: () => _addToCart(prod, price)),
                );
              },
            ),
          ),
          const Divider(color: Colors.cyan),
          Expanded(
            flex: 1,
            child: _cart.isEmpty 
                ? const Center(child: Text('السلة فارغة'))
                : ListView.builder(
                    itemCount: _cart.length,
                    itemBuilder: (ctx, i) => ListTile(
                      dense: true,
                      title: Text(_cart[i].productName),
                      trailing: Text('${_cart[i].totalPrice.toStringAsFixed(2)} ل.س'),
                    ),
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF1E1E2C),
            child: Column(
              children: [
                Text('الإجمالي: ${total.toStringAsFixed(2)} ل.س جديدة', style: GoogleFonts.tajawal(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                Text('ما يعادلها: ${(total / catProv.exchangeRate).toStringAsFixed(2)} \$ (سعر الصرف: ${catProv.exchangeRate})', style: GoogleFonts.tajawal(fontSize: 14, color: Colors.grey)),
                const SizedBox(height: 10),
                ElevatedButton(onPressed: _saveInvoice, style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size(double.infinity, 50)), child: const Text('إصدار الفاتورة وحفظها')),
              ],
            ),
          )
        ],
      ),
    );
  }
}
