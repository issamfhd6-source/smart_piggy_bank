import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/category_model.dart';
import '../../providers/category_provider.dart';

class CategoryListCard extends StatelessWidget {
  final CategoryModel category;
  final CategoryProvider provider;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const CategoryListCard({
    super.key,
    required this.category,
    required this.provider,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final profit = provider.getCategoryBalance(category.id!);
    final savings = provider.calculateCategorySavings(category);

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A3C),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(category.name, style: GoogleFonts.tajawal(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text('الرصيد المتاح: ${profit.toStringAsFixed(2)} ${category.currency}', style: GoogleFonts.tajawal(fontSize: 16, color: Colors.white)),
            Text('التوفير (20%): ${savings.toStringAsFixed(2)}', style: GoogleFonts.tajawal(fontSize: 14, color: Colors.greenAccent)),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit, color: Colors.blueAccent), onPressed: onEdit),
            IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: onDelete),
          ],
        ),
      ),
    );
  }
}
