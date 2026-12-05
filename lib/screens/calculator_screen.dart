import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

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
          Parser p = Parser();
          Expression exp = p.parse(_expression);
          ContextModel cm = ContextModel();
          double eval = exp.evaluate(EvaluationType.REAL, cm);
          _result = eval.toStringAsFixed(2);
        } catch (e) {
          _result = 'خطأ';
        }
      } else {
        _expression += value;
      }
    });
  }

  Widget _buildBtn(String text, {Color color = const Color(0xFF2A2A3C)}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: EdgeInsets.zero,
          ),
          onPressed: () => _onButtonPressed(text == '×' ? '*' : text == '÷' ? '/' : text),
          child: Text(text, style: const TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الآلة الحاسبة'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: Colors.green, size: 30),
            onPressed: () => Navigator.pop(context, double.tryParse(_result) ?? 0.0),
          )
        ],
      ),
      body: Column(
        children: [
          // شاشة العرض
          Expanded(
            flex: 2,
            child: Container(
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SingleChildScrollView(scrollDirection: Axis.horizontal, child: Text(_expression, style: const TextStyle(fontSize: 28, color: Colors.grey))),
                  Text(_result, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                ],
              ),
            ),
          ),
          // الأزرار
          Expanded(
            flex: 5,
            child: Column(
              children: [
                Row(children: [_buildBtn('C', color: Colors.red.shade700), _buildBtn('%'), _buildBtn('÷'), _buildBtn('×')]),
                Row(children: [_buildBtn('7'), _buildBtn('8'), _buildBtn('9'), _buildBtn('-')]),
                Row(children: [_buildBtn('4'), _buildBtn('5'), _buildBtn('6'), _buildBtn('+')]),
                Row(children: [_buildBtn('1'), _buildBtn('2'), _buildBtn('3'), _buildBtn('=')]),
                Row(children: [_buildBtn('00'), _buildBtn('0'), _buildBtn('.'), _buildBtn('')]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
