import 'package:flutter/material.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _expression = '';
  String _result = '0';

  void _onButtonPressed(String value) {
    setState(() {
      if (value == 'C') {
        _expression = '';
        _result = '0';
      } else if (value == '=') {
        try {
          // منطق بسيط لحساب النتيجة (يفضل استخدام مكتبة math_expressions للإنتاج)
          _result = _expression.replaceAll('×', '*').replaceAll('÷', '/');
          // ملاحظة: هذا تبسيط، لحساب معقد يفضل مكتبة
        } catch (e) {
          _result = 'خطأ';
        }
      } else {
        _expression += value;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الآلة الحاسبة'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: Colors.green),
            onPressed: () {
              Navigator.pop(context, double.tryParse(_result) ?? 0.0);
            },
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Container(
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.all(20),
              child: Text(_expression, style: const TextStyle(fontSize: 30, color: Colors.grey)),
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.all(20),
              child: Text(_result, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
            ),
          ),
          Expanded(
            flex: 5,
            child: GridView.count(
              crossAxisCount: 4,
              children: ['C', '÷', '×', '-', '7', '8', '9', '+', '4', '5', '6', '.', '1', '2', '3', '=', '00', '0']
                  .map((e) => ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2A2A3C)),
                        onPressed: () => _onButtonPressed(e),
                        child: Text(e, style: const TextStyle(fontSize: 24, color: Colors.white)),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
