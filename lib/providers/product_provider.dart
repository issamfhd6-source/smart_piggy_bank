import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/invoice_model.dart';
import '../models/invoice_item_model.dart';
import '../data/database_helper.dart';

class ProductProvider with ChangeNotifier {
  List<ProductModel> _products = [];
  List<ProductModel> get products => _products;

  Future<void> loadProducts() async {
    _products = await DatabaseHelper().getProducts();
    notifyListeners();
  }

  Future<void> addProduct({
    required String name,
    required String barcode,
    required double quantity,
    required String unitName,
    required double price,
    required String currency,
    required double currentExchangeRate,
  }) async {
    double basePriceUsd = 0;
    double protectedLira = 0;

    // منطق الحماية من تقلب الصرف
    if (currency == 'دولار') {
      basePriceUsd = price;
      protectedLira = price * currentExchangeRate;
    } else if (currency == 'ل.س جديدة') {
      basePriceUsd = price / currentExchangeRate;
      protectedLira = price;
    } else if (currency == 'ل.س قديمة') {
      double newLira = price / 100.0; // 1 جديدة = 100 قديمة
      basePriceUsd = newLira / currentExchangeRate;
      protectedLira = newLira;
    }

    final newProd = ProductModel(
      name: name,
      barcode: barcode,
      quantity: quantity,
      unitName: unitName,
      basePrice: basePriceUsd, // السعر دائماً يخزن بالدولار كأساس
      baseCurrency: 'دولار', // نخزنه بالدولار عشان الحماية
      purchaseExchangeRate: currentExchangeRate,
      protectedLiraPrice: protectedLira, // السعر الذي لا نبيع تحته أبداً
    );

    await DatabaseHelper().insertProduct(newProd);
    await loadProducts();
  }

  Future<void> deleteProduct(int id) async {
    await DatabaseHelper().deleteProduct(id);
    await loadProducts();
  }

  // دالة لحساب السعر الحالي (تستخدم الحماية إذا نزل الدولار)
  double getCurrentLiraPrice(ProductModel product, double currentRate) {
    double currentCalcLira = product.basePrice * currentRate;
    // إذا السعر الحالي أقل من سعر الحماية، نرجع سعر الحماية
    return currentCalcLira < product.protectedLiraPrice ? product.protectedLiraPrice : currentCalcLira;
  }

  // حفظ الفاتورة
  Future<void> saveInvoice(InvoiceModel invoice, List<InvoiceItemModel> items) async {
    final invoiceId = await DatabaseHelper().insertInvoice(invoice);
    for (var item in items) {
      final newItem = InvoiceItemModel(
        invoiceId: invoiceId,
        productId: item.productId,
        productName: item.productName,
        quantity: item.quantity,
        unitPrice: item.unitPrice,
        currency: item.currency,
        totalPrice: item.totalPrice,
      );
      await DatabaseHelper().insertInvoiceItem(newItem);
    }
  }
}
