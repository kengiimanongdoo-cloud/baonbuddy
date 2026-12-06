import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/db_helper.dart';
import '../models/expense_model.dart';
import 'add_expense_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _allowance = 0.0;
  List<Expense> _expenses = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final data = await DatabaseHelper.instance.getExpenses();
    setState(() {
      _allowance = prefs.getDouble('allowance') ?? 1000.0;
      _expenses = data;
    });
  }

  void _editAllowanceDialog() {
    final controller = TextEditingController(text: _allowance.toStringAsFixed(2));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Total Allowance'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(prefixText: '₱ ', labelText: 'Allowance Amount'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final val = double.tryParse(controller.text);
              if (val != null && val >= 0) {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setDouble('allowance', val);
                _loadData();
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalSpent = _expenses.fold(0.0, (sum, item) => sum + item.amount);
    final balance = _allowance - totalSpent;

    return Scaffold(
      appBar: AppBar(title: const Text('BaonBuddy Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: Colors.indigo,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const Text('Remaining Balance', style: TextStyle(color: Colors.white70, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text(
                      '₱ ${balance.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: balance < 0 ? Colors.redAccent : Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(color: Colors.white24, height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: _editAllowanceDialog,
                          child: Text('Allowance: ₱${_allowance.toStringAsFixed(2)} ✎',
                              style: const TextStyle(color: Colors.white)),
                        ),
                        Text('Spent: ₱${totalSpent.toStringAsFixed(2)}',
                            style: const TextStyle(color: Colors.amberAccent)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Recent Expenses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: _expenses.isEmpty
                  ? const Center(child: Text('No expenses yet. Tap + to add!'))
                  : ListView.builder(
                      itemCount: _expenses.take(5).length,
                      itemBuilder: (context, index) {
                        final item = _expenses[index];
                        return ListTile(
                          leading: CircleAvatar(child: Text(item.category[0])),
                          title: Text(item.title),
                          subtitle: Text('${item.category} • ${item.date}'),
                          trailing: Text('- ₱${item.amount.toStringAsFixed(2)}',
                              style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddExpenseScreen()));
          _loadData();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}