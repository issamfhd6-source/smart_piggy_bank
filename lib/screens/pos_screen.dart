import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/product_provider.dart';
import '../providers/category_provider.dart';
import '../models/invoice_model.dart';
import '../models/invoice_item_model.dart';
import 'barcode_scanner_screen.dart'; // استدعاء شاشة الباركود

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final List<InvoiceItemModel> _cart = [];

  void _addToCart(dynamic prod, double price) {
    setState(() {
      // التحقق إذا المنتج موجود بالسلة مسبقاً عشان نزيد الكمية
      int existingIndex = _cart.indexWhere((item) => item.productId == prod.id);
      
      if (existingIndex != -1) {
        var oldItem = _cart[existingIndex];
        _cart[existingIndex] = InvoiceItemModel(
          invoiceId: 0,
          productId: oldItem.productId,
          productName: oldItem.productName,
          quantity: oldItem.quantity + 1,
          unitPrice: oldItem.unitPrice,
          currency: oldItem.currency,
          totalPrice: oldItem.totalPrice + price,
        );
      } else {
        _cart.add(InvoiceItemModel(
          invoiceId: 0,
          productId: prod.id!,
          productName: prod.name,
          quantity: 1,
          unitPrice: price,
          currency: 'ل.س جديدة',
          totalPrice: price,
        ));
      }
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

  // دالة مسح الباركود
  void _scanBarcode() async {
    final scannedCode = await Navigator.push(context, MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()));
    
    if (scannedCode != null && mounted) {
      final prodProv = Provider.of<ProductProvider>(context, listen: false);
      final catProv = Provider.of<CategoryProvider>(context, listen: false);

      try {
        final prod = prodProv.products.firstWhere((p) => p.barcode == scannedCode);
        final price = prodProv.getCurrentLiraPrice(prod, catProv.exchangeRate);
        _addToCart(prod, price);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تمت إضافة ${prod.name} للسلة')));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('المنتج غير موجود في قاعدة البيانات!'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final catProv = Provider.of<CategoryProvider>(context);
    final prodProv = Provider.of<ProductProvider>(context);

    double total = _cart.fold(0, (sum, item) => sum + item.totalPrice);

    return Scaffold(
      appBar: AppBar(title: const Text('فاتورة جديدة (نقاط البيع)')),
      // زر الباركود العائم
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.purple,
        onPressed: _scanBarcode,
        icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
        label: const Text('مسح باركود', style: TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          // قائمة المنتجات
          Expanded(
            flex: 2,
            child: prodProv.products.isEmpty 
              ? const Center(child: Text('لا توجد منتجات مضافة'))
              : ListView.builder(
                  itemCount: prodProv.products.length,
                  itemBuilder: (ctx, i) {
                    final prod = prodProv.products[i];
                    final price = prodProv.getCurrentLiraPrice(prod, catProv.exchangeRate);
                    return ListTile(
                      title: Text(prod.name, style: GoogleFonts.tajawal(fontWeight: FontWeight.bold)),
                      subtitle: Text('${price.toStringAsFixed(2)} ل.س جديدة | المخزون: ${prod.quantity}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.add_shopping_cart, color: Colors.cyan), 
                        onPressed: () => _addToCart(prod, price)
                      ),
                    );
                  },
                ),
          ),
          const Divider(color: Colors.cyan, height: 1),
          
          // سلة المشتريات
          Expanded(
            flex: 1,
            child: _cart.isEmpty 
                ? const Center(child: Text('السلة فارغة، أضف منتجات أو امسح باركود'))
                : ListView.builder(
                    itemCount: _cart.length,
                    itemBuilder: (ctx, i) => ListTile(
                      dense: true,
                      title: Text('${_cart[i].productName} (x${_cart[i].quantity})'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${_cart[i].totalPrice.toStringAsFixed(2)} ل.س'),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.red, size: 20),
                            onPressed: () => setState(() => _cart.removeAt(i)),
                          )
                        ],
                      ),
                    ),
                  ),
          ),
          
          // شريط الدفع
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF1E1E2C),
            child: Column(
              children: [
                Text('الإجمالي: ${total.toStringAsFixed(2)} ل.س جديدة', style: GoogleFonts.tajawal(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                Text('ما يعادلها: ${(total / catProv.exchangeRate).toStringAsFixed(2)} \$ (سعر الصرف: ${catProv.exchangeRate})', style: GoogleFonts.tajawal(fontSize: 14, color: Colors.grey)),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _cart.isEmpty ? null : _saveInvoice, 
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _cart.isEmpty ? Colors.grey : Colors.green, 
                    minimumSize: const Size(double.infinity, 50)
                  ), 
                  child: const Text('إصدار الفاتورة وحفظها', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
