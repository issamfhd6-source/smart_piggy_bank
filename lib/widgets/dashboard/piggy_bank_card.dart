import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PiggyBankCard extends StatelessWidget {
  final Map<String, String> piggy;
  const PiggyBankCard({super.key, required this.piggy});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF00ADB5), Color(0xFF005F73)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.cyan.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.savings, color: Colors.white, size: 40),
              Text('الحصالة العامة', style: GoogleFonts.tajawal(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _buildMoneyCol('جديدة', piggy['ل.س جديدة']!)),
              Expanded(child: _buildMoneyCol('قديمة', piggy['ل.س قديمة']!)),
              Expanded(child: _buildMoneyCol('دولار', piggy['دولار']!)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMoneyCol(String label, String amount) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.tajawal(fontSize: 14, color: Colors.white70)),
        const SizedBox(height: 5),
        FittedBox( // هاد السطر بيمنع الأرقام تدخل ببعضها
          fit: BoxFit.scaleDown,
          child: Text(amount, style: GoogleFonts.tajawal(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      ],
    );
  }
}
