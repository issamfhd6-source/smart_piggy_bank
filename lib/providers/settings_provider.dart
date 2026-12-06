import 'package:flutter/material.dart';
import '../data/database_helper.dart'; // <--- هاد كان ناقص

class SettingsProvider with ChangeNotifier {
  double _exchangeRate = 152.0;
  double get exchangeRate => _exchangeRate;

  Future<void> loadSettings() async {
    final rate = await DatabaseHelper().getSetting('exchange_rate');
    if (rate != null) {
      _exchangeRate = double.tryParse(rate) ?? 152.0;
      notifyListeners();
    }
  }

  Future<void> updateExchangeRate(double newRate) async {
    _exchangeRate = newRate;
    await DatabaseHelper().saveSetting('exchange_rate', newRate.toString());
    notifyListeners();
  }
}
