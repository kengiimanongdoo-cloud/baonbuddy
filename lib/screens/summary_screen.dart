import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/expense_model.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  List<Expense> _expenses = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await DatabaseHelper.instance.getExpenses();
    setState(() => _expenses = data);
  }

  @override
  Widget build(BuildContext context) {
    final categories = ['Food', 'Transport', 'School Supplies', 'Load/Data', 'Others'];
    final grandTotal = _expenses.fold(0.0, (sum, e) => sum + e.amount);

    return Scaffold(
      appBar: AppBar(title: const Text('Spending Summary')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total Spent: ₱${grandTotal.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final catTotal = _expenses
                      .where((e) => e.category == cat)
                      .fold(0.0, (sum, e) => sum + e.amount);
                  final percent = grandTotal > 0 ? (catTotal / grandTotal) : 0.0;

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(cat, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              Text('₱${catTotal.toStringAsFixed(2)} (${(percent * 100).toStringAsFixed(1)}%)'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(value: percent, minHeight: 8),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}