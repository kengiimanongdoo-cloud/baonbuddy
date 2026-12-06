import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/expense_model.dart';
import 'add_expense_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Expense> _expenses = [];
  String _filter = 'All';
  final List<String> _filters = ['All', 'Food', 'Transport', 'School Supplies', 'Load/Data', 'Others'];

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    final data = await DatabaseHelper.instance.getExpenses();
    setState(() => _expenses = data);
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _filter == 'All'
        ? _expenses
        : _expenses.where((e) => e.category == _filter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Expense History')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: DropdownButtonFormField<String>(
              value: _filter,
              decoration: const InputDecoration(labelText: 'Filter by Category', border: OutlineInputBorder()),
              items: _filters.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
              onChanged: (val) => setState(() => _filter = val!),
            ),
          ),
          Expanded(
            child: filteredList.isEmpty
                ? const Center(child: Text('No records found.'))
                : ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final item = filteredList[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: ListTile(
                          title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${item.category} • ${item.date}\n₱${item.amount.toStringAsFixed(2)}'),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => AddExpenseScreen(expense: item)),
                                  );
                                  _loadExpenses();
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () async {
                                  await DatabaseHelper.instance.deleteExpense(item.id!);
                                  _loadExpenses();
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}