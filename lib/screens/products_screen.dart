import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/product_provider.dart';
import '../providers/category_provider.dart';
import 'add_product_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final catProv = Provider.of<CategoryProvider>(context);
    final prodProv = Provider.of<ProductProvider>(context);

    var displayList = prodProv.products.where((p) => p.name.contains(_search) || p.barcode.contains(_search)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('المنتجات'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'بحث بالاسم أو الباركود...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white12,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
        ),
      ),
      body: displayList.isEmpty
          ? const Center(child: Text('لا توجد منتجات'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: displayList.length,
              itemBuilder: (ctx, i) {
                final prod = displayList[i];
                final currentLira = prodProv.getCurrentLiraPrice(prod, catProv.exchangeRate);
                
                return Card(
                  color: const Color(0xFF2A2A3C),
                  child: ListTile(
                    title: Text(prod.name, style: GoogleFonts.tajawal(fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                    subtitle: Text('المخزون: ${prod.quantity} ${prod.unitName}\nالسعر الحالي: ${currentLira.toStringAsFixed(2)} ل.س جديدة', style: GoogleFonts.tajawal()),
                    trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => prodProv.deleteProduct(prod.id!)),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddProductScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}
